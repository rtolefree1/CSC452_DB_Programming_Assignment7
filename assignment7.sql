SELECT USER FROM DUAL; -- RTOLEFRE

SELECT SYSDATE, USER FROM DUAL; -- 09-NOV-23 RTOLEFRE

-- Q1 (25 pts)
DROP TABLE EMP_TEMP;
CREATE TABLE EMP_TEMP AS
SELECT * FROM EMPLOYEES;

DROP TABLE EMP_LOG;
CREATE TABLE EMP_LOG(
UPDATED_DATE        DATE,
UPDATED_BY          VARCHAR2 (20),
ACTION              VARCHAR2 (30)
);

CREATE OR REPLACE TRIGGER EMP_DELETE
AFTER DELETE ON EMP_TEMP
BEGIN
    INSERT INTO EMP_LOG(UPDATED_DATE, UPDATED_BY, ACTION)
    VALUES(SYSDATE, USER, 'DELETION OCCURRED');
END EMP_DELETE;

DELETE EMP_TEMP WHERE SALARY < 2400;

SELECT * FROM EMP_LOG;

ROLLBACK;
DROP TRIGGER EMP_DELETE;

SELECT * FROM EMP_LOG;

SELECT * FROM EMP_TEMP WHERE SALARY < 2400;

-- Q2 (25 pts)
DROP table Emply_Del_log;

CREATE TABLE EMPLY_DEL_LOG (
   Empno       number (6),
   OLD_fname   Varchar2 (20),
   OLD_lname   varchar2 (25),
   OLD_sal     number (8, 2),
   OLD_mgrno   number  (6),  
   Updated_Date	DATE,
   Updated_By	Varchar2 (15),
   Action         Varchar2 (30)
);

CREATE OR REPLACE TRIGGER EMPLY_DEL_ROW
    AFTER DELETE ON EMP_TEMP
    FOR EACH ROW
BEGIN
    -- SOME EXECUTION
    INSERT INTO EMPLY_DEL_LOG
    VALUES(:OLD.EMPLOYEE_ID,:OLD.FIRST_NAME, :OLD.LAST_NAME, :OLD.SALARY, :OLD.MANAGER_ID, SYSDATE, user, 'DELETION');
END EMPLY_DEL_ROW;

DELETE EMP_TEMP WHERE MANAGER_ID = 108;

SELECT * FROM EMPLY_DEL_LOG;

DROP TRIGGER EMPLY_DEL_ROW;

ROLLBACK;

SELECT * FROM EMPLY_DEL_LOG;
SELECT *
FROM EMPLOYEES
WHERE MANAGER_ID=108;


SELECT *
FROM EMPL_TEMP
WHERE MANAGER_ID=108;

ROLLBACK;

DROP TABLE EMPL_TEMP;
CREATE TABLE EMPL_TEMP AS
    SELECT *
    FROM EMPLOYEES;


-- Q3 (25pts)

DROP table DEPT_LOG;
CREATE TABLE      DEPT_LOG(
   OLD_DEPTNO     NUMBER (4),
   NEW_DEPTNO     NUMBER (4),
   OLD_DEPTNAME   VARCHAR2 (30),
   NEW_DEPTNAME   VARCHAR2 (30),
   OLD_MGRID      NUMBER (6),
   NEW_MGRID      NUMBER (6),
   UPDATED_DATE	  DATE,
   UPDATED_BY	  VARCHAR2 (15),
   ACTION         VARCHAR2 (25)
);


SELECT * FROM DEPT_LOG;
CREATE OR REPLACE TRIGGER DEPT_UPDATE
    AFTER INSERT OR DELETE OR UPDATE OF DEPARTMENT_NAME ON DEPARTMENTS
    FOR EACH ROW

BEGIN
    -- SOME EXECUTION
    IF INSERTING THEN
        INSERT INTO DEPT_LOG VALUES
        (:OLD.DEPARTMENT_ID, :NEW.DEPARTMENT_ID, :OLD.DEPARTMENT_NAME, 
        :NEW.DEPARTMENT_NAME, :OLD.MANAGER_ID, :NEW.MANAGER_ID, SYSDATE, USER,'INSERT');
    ELSIF DELETING THEN
        INSERT INTO DEPT_LOG VALUES
        (:OLD.DEPARTMENT_ID, :NEW.DEPARTMENT_ID, :OLD.DEPARTMENT_NAME, 
        :NEW.DEPARTMENT_NAME, :OLD.MANAGER_ID, :NEW.MANAGER_ID, SYSDATE, USER,'DELETE');
    ELSIF UPDATING THEN
        INSERT INTO DEPT_LOG VALUES
        (:OLD.DEPARTMENT_ID, :NEW.DEPARTMENT_ID, :OLD.DEPARTMENT_NAME, 
        :NEW.DEPARTMENT_NAME,:OLD.MANAGER_ID, :NEW.MANAGER_ID, SYSDATE, USER,'UPDATING');
    ELSE
        DBMS_OUTPUT.PUT_LINE('SOMETHING ELSE IS WRONG');
    END IF;
END DEPT_UPDATE;


COLUMN OLD_DEPTNAME FORMAT A10;
COLUMN NEW_DEPTNAME FORMAT A10;

SELECT * FROM DEPT_LOG;

INSERT INTO DEPARTMENTS VALUES(999, 'DELETEME', NULL, 1800);
UPDATE DEPARTMENTS SET DEPARTMENT_NAME='TEST' WHERE DEPARTMENT_ID=999;
DELETE DEPARTMENTS WHERE DEPARTMENT_ID=999;
SELECT * FROM DEPT_LOG;
DROP TRIGGER DEPT_UPDATE;



ROLLBACK;



set pagesize 60
set serveroutput on
purge recyclebin;

SELECT * from employees;

-- Q4 (25pts)

DROP TABLE EMPL_TEMP;
CREATE TABLE EMPL_TEMP AS
    SELECT *
    FROM EMPLOYEES;
    
ALTER TABLE EMPL_TEMP -- NEEDED TO ADD COLUMN BONUS
ADD BONUS NUMBER(6);

SELECT * FROM EMPL_TEMP;

CREATE OR REPLACE PACKAGE PKG_EMP_BONUS
IS
     TYPE E_Bonus IS RECORD
   ( emp_id   number (6),
     emp_Sal      number (8, 2),
     emp_comm     number (2, 2) , 
     emp_Bonus    number (6) 
     ); 
    
    CURSOR C RETURN E_BONUS;
    
    FUNCTION  Fn_Bonus (empno number)
       RETURN   E_bonus;
END PKG_EMP_BONUS;
       
CREATE OR REPLACE PACKAGE BODY PKG_EMP_BONUS
AS
  
   v         E_bonus;
   dept_id   number (4) := 80;
   total     number (10, 2) := 0 ;
   bonus    number (6) := 0 ;
--   emp_Bonus    number (6) := 0;
   
     Cursor C RETURN E_Bonus IS
     SELECT employee_ID, SALARY, COMMISSION_PCT, BONUS
     FROM EMPL_TEMP
     WHERE  department_id = dept_id ; 

      FUNCTION  Fn_Bonus (empno number)
       RETURN   E_bonus
       IS
       ret      E_Bonus;
       bonus    number (6) := 0 ;    -- these are unnecessary extra variables,
       sal      number (9, 2);          -- for the sake to use existing codes in Q1c 
       comm     number (2, 2);
       
        BEGIN
          
            SELECT 	salary , NVL (commission_pct, 0) 
                INTO    sal, comm
                FROM    EMPL_TEMP	
                Where   employee_ID = empno; 
        
            IF comm >= .3 THEN			-- Nested IF THEN
                IF sal >= 10000   THEN  	bonus := 1400;
                ELSIF sal >= 7000 THEN	bonus := 1300;
                ELSE		 	  	bonus := 1200;
                END IF; 			-- end of nested IF
               
            ELSIF (comm < .3 and comm >= .2) THEN   -- Nested IF THEN
                IF sal >= 10000   THEN 	bonus := 1200;
                ELSIF sal >= 7000 THEN	bonus := 1100;
                ELSE				bonus := 1000;
                END IF; 
             
            ELSIF (comm < .2 and comm >= .1) THEN   -- Nested IF THEN
               IF sal >= 10000   THEN 	bonus := 1100;
               ELSIF sal >= 7000 THEN	bonus := 1000;
               ELSE				bonus := 900;
               END IF;   
              
            ELSE
                bonus := 700;
            END IF;
             
             ret.emp_id    := empno;       -- assign the values into fields of the record variable
             ret.emp_Sal   := sal;
             ret.emp_comm  := comm;
             ret.emp_Bonus := bonus; 
             RETURN ret;
        END Fn_bonus;

BEGIN

    NULL;
    
END;





DECLARE
    -- SOME VARIABLES
    v           PKG_EMP_BONUS.E_Bonus;--EMPL_TEMP%ROWTYPE;--PKG_EMP_BONUS;
    total     number (10, 2) := 0 ;
    dept_id   number (4) := 80;
   -- varBonus    E_bonus;

BEGIN
    -- SOME EXECUTION
    
    DBMS_OUTPUT.PUT_LINE ( 'No        ID      Salary       Comm rate     Bonus');
   DBMS_OUTPUT.PUT_LINE ( '----  -------  -------------  ----------  ----------');
    OPEN PKG_EMP_BONUS.C;
    LOOP
        FETCH PKG_EMP_BONUS.C INTO v;    
        EXIT WHEN PKG_EMP_BONUS%NOTFOUND;
--   For indx in pkg_var.C LOOP
      v := PKG_EMP_BONUS.Fn_Bonus ( v.employee_id); 
           
      DBMS_OUTPUT.PUT_LINE ( RPAD (c%rowcount, 6) ||
      LPAD (v.emp_id, 6)  || '     ' || To_char (v.emp_sal, '$99,999') ||
      LPAD (v.emp_comm, 15)  || '  '||To_char (v.emp_bonus, '$99,999') );
     total := total + v.emp_bonus ;
   END loop;
   DBMS_OUTPUT.PUT_LINE ( CHR (10) ||'The total bonus for department '|| dept_id ||
        ' is:' || To_char (total, '$99,999') );
    
END;