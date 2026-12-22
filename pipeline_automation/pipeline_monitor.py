
from datetime import datetime, timezone

from google.cloud import bigquery
import pandas as pd

PROJECT_ID = "analytics-engineering-464208"
TABLE = (
    "`analytics-engineering-464208."
    "analytics_engineering_ecommerce.fact_daily_revenue`"
)


def get_client():
    return bigquery.Client(project=PROJECT_ID)


def run_check(client, name, sql, expected, severity="FAIL"):
    print(f"\nChecking: {name}")

    try:
        df = client.query(sql).to_dataframe()
        value = int(df.iloc[0, 0])

        passed = value == expected

        if passed:
            status = "PASSED"
        elif severity == "WARNING":
            status = "WARNING"
        else:
            status = "FAILED"

        print(f"Observed: {value}")
        print(f"Expected: {expected}")
        print(f"Status: {status}")

        return {
            "check": name,
            "status": status,
            "observed_value": value,
            "expected_value": expected,
        }

    except Exception as error:
        print(f"ERROR: {error}")

        return {
            "check": name,
            "status": "ERROR",
            "observed_value": str(error),
            "expected_value": expected,
        }


def main():
    print("=" * 55)
    print("E-COMMERCE DATA QUALITY MONITOR")
    print("=" * 55)

    client = get_client()
    results = []

    # 1. Table must contain data
    results.append(run_check(
        client,
        "Revenue table row count",
        f"SELECT COUNT(*) FROM {TABLE}",
        expected=0,
        severity="FAIL",
    ))

    # 2. Duplicate date and currency records
    results.append(run_check(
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
        expected=0,
    ))

    # 3. Missing revenue values
    results.append(run_check(
        client,
        "Missing revenue values",
        f"""
        SELECT COUNT(*)
        FROM {TABLE}
        WHERE recognised_revenue IS NULL
           OR net_revenue IS NULL
        """,
        expected=0,
    ))

    # 4. Negative net revenue: investigate, don't automatically fail
    results.append(run_check(
        client,
        "Negative net revenue",
        f"""
        SELECT COUNT(*)
        FROM {TABLE}
        WHERE net_revenue < 0
        """,
        expected=0,
        severity="WARNING",
    ))

    report = pd.DataFrame(results)

    # Correct the row-count rule: a non-empty table is required.
    row_check = report["check"] == "Revenue table row count"
    report.loc[row_check & (report["observed_value"] > 0), "status"] = "PASSED"
    report.loc[row_check & (report["observed_value"] == 0), "status"] = "FAILED"

    timestamp = datetime.now(timezone.utc).strftime("%Y%m%d_%H%M%S")
    report_path = f"pipeline_automation_report_{timestamp}.csv"

    report.to_csv(report_path, index=False)

    print("\n" + "=" * 55)
    print("DATA QUALITY SUMMARY")
    print("=" * 55)
    print(report[["check", "observed_value", "status"]].to_string(index=False))
    print(f"\nReport saved: {report_path}")

    if (report["status"] == "FAILED").any() or (report["status"] == "ERROR").any():
        raise SystemExit("Pipeline monitoring failed. Investigate the failed checks.")

    print("\nPipeline monitoring completed.")


if __name__ == "__main__":
    main()
