-- Intent: keep a minimal standalone PL/SQL procedure example for this repo.
-- The sales table/aggregate cursor demo is implemented in app/create_proc.py.
CREATE OR REPLACE PROCEDURE hello_aws_plsql(
    p_name IN VARCHAR2,
    p_msg OUT VARCHAR2
) AS
BEGIN
    p_msg := 'Hello ' || p_name || ' from Amazon RDS for Oracle';
END;
/
