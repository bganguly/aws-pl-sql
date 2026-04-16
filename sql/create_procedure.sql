CREATE OR REPLACE PROCEDURE hello_aws_plsql(
    p_name IN VARCHAR2,
    p_msg OUT VARCHAR2
) AS
BEGIN
    p_msg := 'Hello ' || p_name || ' from Amazon RDS for Oracle';
END;
/
