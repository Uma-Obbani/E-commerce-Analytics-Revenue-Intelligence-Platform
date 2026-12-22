
import subprocess
import sys
from pathlib import Path
from datetime import datetime

# Project paths
PROJECT_ROOT = Path(__file__).resolve().parent.parent
DBT_PROJECT = PROJECT_ROOT / "ecommerce_revenue_intelligence"
MONITOR_SCRIPT = PROJECT_ROOT / "pipeline_automation" / "pipeline_monitor.py"

DBT_EXCLUDE = ["path:models/**/hf_*"]


def run_command(command, working_directory):
    print("\nExecuting:", " ".join(command))

    result = subprocess.run(
        command,
        cwd=working_directory,
        check=False
    )

    if result.returncode != 0:
        raise RuntimeError(
            f"Command failed: {' '.join(command)}"
        )


def main():
    start_time = datetime.now()

    print("=" * 60)
    print("E-COMMERCE AUTOMATED DATA PIPELINE")
    print("=" * 60)

    try:
        # 1. Check dbt project
        run_command(
            ["dbt", "debug"],
            DBT_PROJECT
        )

        # 2. Run non-HF dbt models
        run_command(
            ["dbt", "run", "--exclude"] + DBT_EXCLUDE,
            DBT_PROJECT
        )

        # 3. Run non-HF dbt tests
        run_command(
            ["dbt", "test", "--exclude"] + DBT_EXCLUDE,
            DBT_PROJECT
        )

        # 4. Execute BigQuery data-quality checks
        run_command(
            [sys.executable, str(MONITOR_SCRIPT)],
            PROJECT_ROOT
        )

        print("\n" + "=" * 60)
        print("PIPELINE COMPLETED SUCCESSFULLY")
        print("Duration:", datetime.now() - start_time)
        print("=" * 60)

    except Exception as error:
        print("\nPIPELINE FAILED")
        print("Reason:", error)
        sys.exit(1)


if __name__ == "__main__":
    main()
