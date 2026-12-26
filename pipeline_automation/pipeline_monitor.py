
from datetime import datetime, timezone

from google.cloud import bigquery
import pandas as pd

PROJECT_ID = "analytics-engineering-464208"

TABLE = (
    "`analytics-engineering-464208."
    "analytics_engineering_ecommerce.fact_daily_revenue`"
)

# Monitoring configuration
MAX_DATA_AGE_DAYS = 30
MIN_EXPECTED_ROWS = 1
REVENUE_TOLERANCE = 0.01

REQUIRED_COLUMNS = [
    "order_date",
    "currency",
    "total_orders",
    "recognised_revenue",
    "total_refunds",
    "net_revenue",
]


def get_client():
    return bigquery.Client(project=PROJECT_ID)


def create_result(
    name,
    status,
    observed,
    expected,
    severity,
    message="",
):
    return {
        "check_name": name,
        "status": status,
        "severity": severity,
        "observed_value": str(observed),
        "expected_value": str(expected),
        "message": message,
        "execution_timestamp": datetime.now(
            timezone.utc
        ).isoformat(),
    }


def run_count_check(
    client,
    name,
    sql,
    severity="FAIL",
):
    print(f"\nChecking: {name}")

    try:
        value = int(
            list(client.query(sql).result())[0][0]
        )

        status = "PASSED" if value == 0 else (
            "WARNING" if severity == "WARNING" else "FAILED"
        )

        return create_result(
            name,
            status,
            value,
            0,
            severity,
            "No issues found" if value == 0 else
            f"{value} issue(s) detected",
        )

    except Exception as error:
        return create_result(
            name,
            "ERROR",
            str(error),
            "Query should execute successfully",
            severity,
            str(error),
        )


def check_table_volume(client):
    print("\nChecking: Table volume")

    try:
        sql = f"SELECT COUNT(*) FROM {TABLE}"
        count = int(
            list(client.query(sql).result())[0][0]
        )

        status = (
            "PASSED"
            if count >= MIN_EXPECTED_ROWS
            else "FAILED"
        )

        return create_result(
            "Table volume",
            status,
            count,
            f">= {MIN_EXPECTED_ROWS}",
            "FAIL",
            "Table contains records" if count > 0
            else "Table is empty",
        )

    except Exception as error:
        return create_result(
            "Table volume",
            "ERROR",
            str(error),
            "Query should execute successfully",
            "FAIL",
            str(error),
        )


def check_freshness(client):
    print("\nChecking: Data freshness")

    try:
        sql = f"""
            SELECT DATE_DIFF(
                CURRENT_DATE(),
                MAX(order_date),
                DAY
            )
            FROM {TABLE}
        """

        result = list(client.query(sql).result())[0][0]

        if result is None:
            return create_result(
                "Data freshness",
                "FAILED",
                "No date available",
                f"Latest data within {MAX_DATA_AGE_DAYS} days",
                "FAIL",
                "No revenue dates found",
            )

        age = int(result)

        status = (
            "PASSED"
            if age <= MAX_DATA_AGE_DAYS
            else "WARNING"
        )

        return create_result(
            "Data freshness",
            status,
            f"{age} days old",
            f"<= {MAX_DATA_AGE_DAYS} days old",
            "WARNING",
            "Data is recent" if age <= MAX_DATA_AGE_DAYS
            else "Latest revenue date is older than expected",
        )

    except Exception as error:
        return create_result(
            "Data freshness",
            "ERROR",
            str(error),
            f"<= {MAX_DATA_AGE_DAYS} days old",
            "WARNING",
            str(error),
        )


def check_schema(client):
    print("\nChecking: Schema integrity")

    try:
        required = ", ".join(
            f"'{column}'" for column in REQUIRED_COLUMNS
        )

        sql = f"""
            SELECT COUNT(*)
            FROM UNNEST([{required}]) AS required_column
            WHERE required_column NOT IN (
                SELECT column_name
                FROM
                `analytics-engineering-464208.
                analytics_engineering_ecommerce.INFORMATION_SCHEMA.COLUMNS`
                WHERE table_name = 'fact_daily_revenue'
            )
        """

        missing = int(
            list(client.query(sql).result())[0][0]
        )

        status = "PASSED" if missing == 0 else "FAILED"

        return create_result(
            "Schema integrity",
            status,
            missing,
            0,
            "FAIL",
            "All required columns exist" if missing == 0
            else f"{missing} required column(s) missing",
        )

    except Exception as error:
        return create_result(
            "Schema integrity",
            "ERROR",
            str(error),
            "All required columns must exist",
            "FAIL",
            str(error),
        )


def main():
    print("=" * 60)
    print("ADVANCED DATA OBSERVABILITY ENGINE")
    print("=" * 60)

    client = get_client()
    results = []

    # 1. Table volume
    results.append(check_table_volume(client))

    # 2. Data freshness
    results.append(check_freshness(client))

    # 3. Schema integrity
    results.append(check_schema(client))

    # 4. Duplicate business keys
    results.append(run_count_check(
        client,
        "Duplicate date and currency records",
        f"""
            SELECT COUNT(*)
            FROM (
                SELECT order_date, currency
                FROM {TABLE}
                GROUP BY order_date, currency
                HAVING COUNT(*) > 1
            )
        """,
    ))

    # 5. Missing critical revenue values
    results.append(run_count_check(
        client,
        "Missing revenue values",
        f"""
            SELECT COUNT(*)
            FROM {TABLE}
            WHERE order_date IS NULL
               OR currency IS NULL
               OR recognised_revenue IS NULL
               OR net_revenue IS NULL
        """,
    ))

    # 6. Negative net revenue: investigate, do not automatically fail
    results.append(run_count_check(
        client,
        "Negative net revenue",
        f"""
            SELECT COUNT(*)
            FROM {TABLE}
            WHERE net_revenue < 0
        """,
        severity="WARNING",
    ))

    # 7. Revenue reconciliation
    results.append(run_count_check(
        client,
        "Revenue reconciliation",
        f"""
            SELECT COUNT(*)
            FROM {TABLE}
            WHERE ABS(
                recognised_revenue
                - COALESCE(total_refunds, 0)
                - net_revenue
            ) > {REVENUE_TOLERANCE}
        """,
    ))

    report = pd.DataFrame(results)

    timestamp = datetime.now(
        timezone.utc
    ).strftime("%Y%m%d_%H%M%S")

    report_path = (
        f"pipeline_automation/observability_report_{timestamp}.csv"
    )

    report.to_csv(report_path, index=False)

    print("\n" + "=" * 60)
    print("OBSERVABILITY SUMMARY")
    print("=" * 60)

    print(
        report[
            ["check_name", "status", "severity", "observed_value"]
        ].to_string(index=False)
    )

    print(f"\nReport saved: {report_path}")

    failed = report["status"].isin(["FAILED", "ERROR"]).any()

    if failed:
        raise SystemExit(
            "Data observability detected critical failures."
        )

    print("\nData observability completed.")


if __name__ == "__main__":
    main()
