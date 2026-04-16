import os
from pathlib import Path

import oracledb


def load_env_file(env_path: Path) -> None:
    if not env_path.exists():
        return

    for line in env_path.read_text().splitlines():
        if not line or line.strip().startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        os.environ.setdefault(key.strip(), value.strip())


def required_env(name: str) -> str:
    value = os.getenv(name)
    if not value:
        raise RuntimeError(f"Missing required environment variable: {name}")
    return value


def validate_runtime_inputs(env_path: Path) -> None:
    if not env_path.exists():
        raise RuntimeError(
            "Missing .env.rds. Run ./scripts/infra-up.sh first to provision RDS and write DB_HOST/DB_PORT/DB_SERVICE/DB_USER/DB_PASSWORD."
        )

    required_names = ["DB_HOST", "DB_PORT",
                      "DB_SERVICE", "DB_USER", "DB_PASSWORD"]
    missing = [name for name in required_names if not os.getenv(name)]
    if missing:
        raise RuntimeError(
            f"Missing required environment variables in .env.rds: {', '.join(missing)}"
        )


def run_first_data_test(cursor: oracledb.Cursor) -> None:
    # Reset the demo table so reruns are deterministic.
    cursor.execute(
        """
        BEGIN
            EXECUTE IMMEDIATE 'DROP TABLE sales_demo PURGE';
        EXCEPTION
            WHEN OTHERS THEN
                IF SQLCODE != -942 THEN
                    RAISE;
                END IF;
        END;
        """
    )

    cursor.execute(
        """
        CREATE TABLE sales_demo (
            sale_id NUMBER PRIMARY KEY,
            category VARCHAR2(20) NOT NULL,
            amount NUMBER(10, 2) NOT NULL
        )
        """
    )

    rows = [
        (1, "books", 24.50),
        (2, "books", 10.00),
        (3, "cloud", 99.00),
        (4, "cloud", 51.00),
        (5, "snacks", 8.75),
    ]
    cursor.executemany(
        "INSERT INTO sales_demo (sale_id, category, amount) VALUES (:1, :2, :3)",
        rows,
    )

    cursor.execute(
        """
        SELECT category,
               COUNT(*) AS row_count,
               SUM(amount) AS total_amount,
               ROUND(AVG(amount), 2) AS avg_amount
        FROM sales_demo
        GROUP BY category
        ORDER BY category
        """
    )
    print("Aggregated sales by category:")
    for category, row_count, total_amount, avg_amount in cursor:
        print(
            f"- {category}: rows={row_count}, total={total_amount:.2f}, avg={avg_amount:.2f}"
        )


def main() -> None:
    repo_root = Path(__file__).resolve().parents[1]
    env_path = repo_root / ".env.rds"
    load_env_file(env_path)
    validate_runtime_inputs(env_path)

    host = required_env("DB_HOST")
    port = int(required_env("DB_PORT"))
    service_name = required_env("DB_SERVICE")
    username = required_env("DB_USER")
    password = required_env("DB_PASSWORD")

    dsn = oracledb.makedsn(host=host, port=port, service_name=service_name)

    create_proc_sql = (repo_root / "sql" / "create_procedure.sql").read_text()

    with oracledb.connect(user=username, password=password, dsn=dsn) as connection:
        with connection.cursor() as cursor:
            cursor.execute(create_proc_sql)
            out_value = cursor.var(str)
            cursor.callproc("hello_aws_plsql", ["Bikram", out_value])
            print(out_value.getvalue())

            run_first_data_test(cursor)
        connection.commit()


if __name__ == "__main__":
    main()
