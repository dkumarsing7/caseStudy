System Design Specification
For
Modular 
Banking Management System
Start 
Date:
 
22
/06/2026.
 
Prepared By: 
Deepak Kumar
Revision History
Version No.
Date
Originator
Reason for Change
       
     
      
Document Control
Name
Role
Document Authority
Distribution for Review
Distribution for Final Review
Table of Contents
1: Introduction
5
1.1 Purpose
5
1.2 Scope
5
1.3 Objectives
6
1.4 Banking Workflow
6
1.5 System Features
7
2: System Overview
7
2.1: Architecture
7
2.2: Flow Chart
8
2.2.1 System Flow
9
2.2.2 Admin Flow
10
2.2.3 Employee Flow
11
2.3: Use Case Diagram
12
2.4: Data Flow Diagram (DFD)
13
2.4.1 Level 1
13
2.4.2 Level 2
13
2.4.3 Level 3
14
3. Development Tools
15
3.1 Front End Technology
15
Features
15
3.2 Back End Technology
16
Database Features
16
3.3 ER Diagram
17
4. Data Dictionary
18
4.0.1 Naming Standards
18
Naming Rules
18
4.0.2 Coding Standards
18
Indentation
18
Program Structure
19
Comment Standards
19
SQL Standards
19
4.0.3 Error Handling Standards
19
Error Code Format
19
Module Codes
20
4.0.4 Function Key Standards
20
4.0.5 ID Generation Standards
21
Generation Rules
21
4.1 Physical File (PF) Structures
21
1. PFEMP : Stores employee information.
21
2. PFUSER : Stores login and authentication details of application users.
22
3. PFCUST : Stores customer master information.
22
4. PFACC : Stores customer account information.
23
5. PFTRAN : Stores banking transaction details.
23
6. PFLOAN : Stores loan information.
24
7. PFAUDIT : Stores audit trail information.
24
8. PFSECQ: Stores Security Question.
25
5. Screen Designs
26
5.1 Login Module
26
5.1.1 Login Screen
26
5.1.2 Password Reset Screen (Window)
27
5.2 Admin Module
28
5.2.1 Admin Menu
28
5.3 Employee Module
41
5.3.1 Employee Menu
41
1: Introduction
The Banking Management System is an integrated banking solution developed on the IBM 
I
 (AS400) platform. The system is designed to automate and manage core banking operations such as customer management, account management, transaction processing, loan management, audit tracking, and report generation.
The application provides role-based access to Administrators and Employees through a secure authentication mechanism. Administrators are responsible for managing users, employees, audit logs, and reports, while Employees handle day-to-day banking operations including customer onboarding, account maintenance, transactions, loans, and customer inquiries.
The system follows a modular architecture using RPGLE, SQLRPGLE, CLLE, Service Programs, Display Files, and DB2 for IBM 
I
. The objective is to provide a secure, reliable, and efficient banking environment while ensuring data integrity, auditability, and operational efficiency.
1.1 Purpose
The purpose of the Banking Management System is to provide a centralized platform for managing banking operations electronically. The system aims to reduce manual effort, improve processing accuracy, 
keep
 transaction history, and provide secure access to banking data.
Key objectives include:
Customer information management
Account creation and 
maintenance.
Deposit, withdrawal, and fund transfer 
processing.
Loan management and 
tracking.
User and employee administration
.
Audit logging and security 
monitoring.
Report generation and business 
analysis.
1.2 Scope
The Banking Management System covers the following functional areas:
Administration
User Management
Employee Management
Audit Log Monitoring
Report
 Generation
Banking Operations
Customer Management
Account Management
Transaction Processing
Loan Management
Customer Inquiry
Security and Control
User Authentication
Role-Based Authorization
Audit Trail Maintenance
Commitment Control
Record Locking and Data Integrity
The system is intended for use by authorized bank personnel and provides a secure environment for managing banking activities and customer records.
1.3 Objectives
The primary objectives of the Banking Management System are:
Automate daily banking operations.
Improve data accuracy and consistency.
Provide secure role-based access.
Maintain complete audit history.
Reduce manual paperwork and processing time.
Support efficient customer service.
Ensure transaction integrity through commitment control.
Generate operational and management reports.
1.4 Banking Workflow
The Banking Management System follows a role-based workflow:
LOGIN
→ User Authentication
→ Role Validation
ADMIN
→ User Management
→ Employee Management
→ Audit Logs
→ Reports
EMPLOYEE
→ Customer Management
→ Account Management
→ Transaction Processing
   
→ Loan Management
 
→ Customer Inquiry
All activities are validated, logged, and stored within the centralized DB2 database to ensure security, traceability, and operational efficiency.
1.5 
System Features
Secure Login Authentication
Role-Based Access Control
Customer Management
Account Management
Deposit Processing
Withdrawal Processing
Fund Transfer
Loan Management
Audit Logging
Report
 Generation
Message Subfile Support
Commitment Control
Record Locking Mechanism
DB2 Database Integration
Modular Service Program Architecture
2: System Overview
2.1: Architecture
The Banking Management System is a centralized banking application developed on the IBM 
I
 (AS400) platform. The system is designed using a modular architecture where business logic, database operations, user interface, and utility functions are separated into individual modules and service programs.
The application uses Display Files (DSPF) for user interaction, RPGLE and SQLRPGLE programs for business processing, CLLE programs for application control, and DB2 for IBM 
I
 as the backend database.
The system follows a role-based architecture where users are authenticated and authorized based on their assigned role before accessing banking functions.
Architecture Components
Presentation Layer
Display Files (DSPF)
Message Subfile
Menu Screens
Maintenance Screens
Inquiry Screens
Business Layer
RPGLE Programs
SQLRPGLE Programs
Modules
Service Programs
Database Layer
Physical Files (PF)
Logical Files (LF)
SQL Tables
DB2 for IBM 
I
Control Layer
CL Programs
Binding Directory
Commitment Control
Audit Logging
2.2: Flow Chart
The application workflow begins with user authentication and role validation.
2.2.1 System Flow
2.2.
2
 
Admin Flow
2.2.
3
 
Employee Flow
3. Development Tools
3.1 Front End Technology
The Banking Management System is developed using IBM 
I
 Display Files (DSPF) and RPGLE programs to provide a green-screen (5250) user interface.
The user interface supports:
24x80 Green Screen Interface
Menu Driven Navigation
Subfile Processing
Message Subfile Support
Function Key Navigation
Role Based Menus
Inquiry and Maintenance Screens
Standard Header and Footer Formats
Features
Fast Response Time
Consistent Screen Layout
User Friendly Navigation
Error Message Handling Through MSGF
3.2 Back End Technology
DB2 for IBM 
I
 is used as the primary database for storing and managing banking information.
The database is responsible for:
Customer Data Management
Account Information Management
Transaction Storage
Loan Information Management
Audit Trail Maintenance
Report Data Generation
Database Features
Relational Database Architecture
SQL Support
Data Integrity
Transaction Control
Record Level Locking
High Availability
3.
3
 ER Diagram
4. Data Dictionary
A Data Dictionary is a centralized repository that defines all database objects, fields, programs, modules, service programs, display files, and naming conventions used within the Banking Management System.
The purpose of the Data Dictionary is to ensure consistency, maintainability, and standardization throughout the application.
4.1 Physical File (PF) Structures
1
. 
PFEMP
 : Stores employee information.
Sr. No
Field Name
Type
Key
Description
1
EMPID
CHAR(8)
PK
Employee ID
2
EMPNAME
CHAR(30)
Employee Name
3
EMPMAIL
CHAR(50)
Email Address
4
EMPPHN
CHAR(10)
Mobile Number
5
EMPDESG
CHAR(15)
Designation
6
EMPJOIN
DATE
Joining Date
7
EMPSTS
CHAR(1)
Employee Status (A/I)
8
EMPADDR
CHAR(50)
Address
9
EMPAADHR
CHAR(12)
Aadhaar Number
2. 
PFUSER
 : Stores login and authentication details of application users.
Sr. No
Field Name
Type
Key
Description
1
USRID
CHAR(8)
PK
User ID
2
EMPID
CHAR(8)
FK
Employee ID
3
USRPWD
CHAR(20)
User Password
4
USRROLE
CHAR(5)
User Role (ADMIN/EMP)
5
SECQID
CHAR(2)
FK
Security Question ID
6
SECANS
CHAR(30)
Security Answer
7
USRSTS
CHAR(1)
User Status (A/I)
8
USRLGNDT
DATE
Last Login Date
9
USRLGNTM
TIME
Last Login Time
10
USRCRTDT
DATE
Created Date
11
USRCRTBY
CHAR(8)
Created By
3. 
PFCUST
 : Stores customer master information.
Sr. No
Field Name
Type
Key
Description
1
CUSTID
CHAR(8)
PK
Customer ID
2
CUSNAME
CHAR(30)
Customer Name
3
CUSPHN
CHAR(10)
Mobile Number
4
CUSEMAIL
CHAR(50)
Email Address
5
CUSAADHR
CHAR(12)
Aadhaar Number
6
CUSPAN
CHAR(10)
PAN Number
7
CUSDOB
DATE
Date of Birth
8
CUSADDR
CHAR(50)
Address
9
CUSCITY
CHAR(20)
City
10
CUSSTS
CHAR(1)
Customer Status
11
CRTDATE
DATE
Created Date
12
CRTBY
CHAR(8)
Created By
4. 
PFACC
 : Stores customer account information.
Sr. No
Field Name
Type
Key
Description
1
ACCTNO
CHAR(8)
PK
Account Number
2
CUSTID
CHAR(8)
FK
Customer ID
3
ACCTYP
CHAR(5)
FK
Account Type
4
BALANCE
DEC(15,2)
Available Balance
5
ACTOPNDT
DATE
Account Open Date
6
ACTSTS
CHAR(1)
Account Status
7
NOMNAME
CHAR(30)
Nominee Name
8
NOMREL
CHAR(15)
Nominee Relation
9
CRTDATE
DATE
Created Date
10
CRTBY
CHAR(8)
Created By
5. 
PFTRAN
 : Stores banking transaction details.
Sr. No
Field Name
Type
Key
Description
1
TRNID
CHAR(8)
PK
Transaction ID
2
ACCTNO
CHAR(8)
FK
Account Number
3
TRNTYP
CHAR(5)
FK
Transaction Type
4
TRNAMT
DEC(15,2)
Transaction Amount
5
TRNDATE
DATE
Transaction Date
6
TRNTIME
TIME
Transaction Time
7
EMPID
CHAR(8)
FK
Processed By
8
TRNREF
CHAR(20)
Reference Number
9
TRNSTS
CHAR(1)
Status
10
AVLBAL
DEC(15,2)
Balance After Transaction
6. 
PFLOAN
 : Stores loan information.
Sr. No
Field Name
Type
Key
Description
1
LOANID
CHAR(8)
PK
Loan ID
2
CUSTID
CHAR(8)
FK
Customer ID
3
LOANTYP
CHAR(5)
FK
Loan Type
4
LOANAMT
DEC(15,2)
Loan Amount
5
INTREST
DEC(5,2)
Interest Rate (%)
6
TENURE
DEC(3,0)
Loan Tenure (Months)
7
EMIAMT
DEC(15,2)
EMI Amount
8
EMIPAID
DEC(3,0)
Number of EMIs Paid
9
OUTAMT
DEC(15,2)
Outstanding Amount
10
LOANSTS
CHAR(1)
Loan Status
11
APPLDT
DATE
Application Date
12
EMPID
CHAR(8)
FK
Processed/Approved 
By
 Employee
7. 
PFAUDIT
 : Stores audit trail information.
Sr. No
Field Name
Type
Key
Description
AUDID
CHAR(8)
PK
Audit ID
USRID
CHAR(8)
FK
User ID
ACTION
CHAR(10)
Activity Performed
ENTKEY
CHAR(20)
Primary Key Value
OLDVAL
CHAR(100)
Previous Value
NEWVAL
CHAR(100)
New Value
RESULT
CHAR(1)
S/F
AUDDATE
DATE
Audit Date
AUDTIME
TIME
Audit Time
8. 
PFSECQ
: 
Stores
 Security Question.
Sr. No
Field Name
Type
Key
Description
1
SECQID
CHAR(2)
PK
Security Question ID
2
SECQUES
CHAR(60)
Security Question
3
SECQSTS
CHAR(1)
Status (A=Active, I=Inactive)
5. Screen Designs
5.1 Login Module
5.1.1 Login Screen
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
BANKING MANAGEMENT SYSTEM
======================================================================
                                                                                                                                  
Date : DD/MM/YYYY   
Time : HH:MM:SS
                                                                                                                                  
----------------------------------------------------------------------
                                                                                                                                  
Welcome to Banking Management System
Please enter your User ID and Password to continue
User ID      : ____________
Password     : ____________
                                                                                            
                             
----------------------------------------------------------------------
                                                                                                                                  
Press Enter to Login
                                                                                                               
======================================================================
F3=Exit       F5=Refresh
        F9=Forgot Password
======================================================================
Functions
Authenticate user using User ID and Password. 
Verify user role (Admin/Employee). 
Allow access to the system. 
Record login activity in Audit Log. 
Redirect user to appropriate menu. 
Validations
User ID
Cannot be blank. 
Must exist in 
PFUSER
. 
User account must be Active. 
Password
Cannot be blank. 
Must match the password stored in 
PFUSER
. 
Login Validation
Validate User ID and Password combination. 
Reject invalid credentials. 
Allow only active users to log in.
5.1.2 Password Reset Screen (Window)
+==========================================================+
|                  Reset User Password                     |
+==========================================================+
|                                                          |
|   User ID . . . . . . . :  __________     
Press Enter    |
|                                                          |
|   Security Question . . :  __________________________    |
|                                                          |
|   Answer . . . . . . .  :  ______________________        |
|                                                          |
|   New Password . . . .  :  ____________                  |
|   Confirm Password . .  :  ____________                  |
|                                                          |
|   Message . . . . . . . :  __________________________    |
|                                                          |
|----------------------------------------------------------|
|  F3=Exit   F5=Refresh   
F6
=
Reset
     
F12=Cancel    
     
 
|
+==========================================================+
Functions
Verify User Identity 
Reset User Password 
Update Login Credentials 
Return to Login Screen 
Validations
User ID must exist. 
User account must be Active. 
Security Answer must match the stored answer. 
New Password cannot be blank. 
Confirm Password must match New Password. 
New Password must meet the minimum password length. 
Display an appropriate success or error message after processing. 
5.2 Admin Module
5.2.1 Admin Menu
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
Date : DD/MM/YYYY    
 
Banking Management System        
Time : 
HH:MM:SS
 Name
 : ADMIN01       
 
  
 
Administrator Menu
======================================================================
                    Type Choice, Press Enter
                     1. 
Employee 
Management
                     2. 
User 
Management
                     3. Audit Logs
                     4. Reports
                    90. Logout
 Selection ===> ___
======================================================================
 F3=Exit     F5=Refresh     
F8=New Employee Setup   
======================================================================
Functions
Display administrator menu options. 
Allow navigation to User Management. 
Allow navigation to Employee Management. 
Allow viewing of Audit Logs. 
Allow access to Reports. 
Allow administrator to Logout from the system. 
Employee Onboarding (Employee → User)
 
Validations
Selection
Cannot be blank. 
Must be a valid menu option. 
Accept only 1, 2, 3, 4, or 90.
5.2.
2
 Employee Management (Subfile)
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
 Date : DD/MM/YYYY    Banking Management System        Time : HH:MM:SS
Employee Management
======================================================================
 Type options, press Enter.
   2=Edit    4=Delete    5=Display
 OPT
Emp ID
Employee Name
Status
Phone
 ___  
EMP00001   
Amit Sharma            A
nnnnnnnnn
 ___  
EMP00002   
Raj Verma              A
nnnnnnnnn
 ___  
EMP00003   
Neha Jain              I
nnnnnnnnn
 ___  
EMP00004   
Amit Sharma            A
nnnnnnnnn
 ___  
EMP00005   
Raj Verma              A
nnnnnnnnn
 ___  
EMP00006   
Neha Jain              I
nnnnnnnnn
 ___  
EMP00007   
Amit Sharma            A
nnnnnnnnn
 ___  
EMP00008   
Raj Verma              A
nnnnnnnnn
 ___  
EMP00009   
Neha Jain              I
nnnnnnnnn
 ___  
EMP00010   
Amit Sharma            A
nnnnnnnnn
 ___  
EMP00012   
Raj Verma              A
nnnnnnnnn
 ___  
EMP00013   
Neha Jain              I
nnnnnnnnn
======================================================================
 F3=Exit   F5=Refresh   F6=Add   F12=Cancel
======================================================================
Functions
Display list of employees. 
Add new employee information. 
Edit existing employee details. 
Delete employee records. 
Display employee information. 
View employee status and contact details. 
Refresh employee list. 
Validations
Employee 
record
 must exist for Edit, Delete, and Display operations. 
Mandatory employee information must be entered. 
Employee ID must be unique for new employees. 
Employee data is processed only after successful validation. 
5.2.
3
 Employee Detail
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
======================================================================
Employee Detail
======================================================================
 
Employee ID . . . . : EMP00001
 User ID . . . . . . : USR00001
 Employee Name . . . : _______________________
 Mobile . . . . . .  : __________
 Email . . . . . . . : _______________________
 Designation . . . . : MANAGER
 Status . . . . . .  : A
 Join Date . . . . . : YYYY/MM/DD
 Aadhaar No. . . . . : XXXX XXXX XXXX
 Address . . . . . . : ______________________________________________
                       ______________________________________________
                       ______________________________________________
======================================================================
 F3=Exit   F8=Save   F12=Cancel
======================================================================
Functions
Add new employee information. 
Modify existing employee details. 
Display employee information. 
Maintain employee contact details. 
Maintain employee designation and status. 
Maintain employee address information. 
Save employee details. 
Validations
Mandatory employee information must be entered. 
Employee ID must be unique for new employees. 
Valid status and designation values. 
Employee details are saved only after successful validation. 
System-generated information cannot be modified manually. 
5.2.
4
 User Management (Subfile)
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
 Date : DD/MM/YYYY    Banking Management System       
Time  : 
HH:MM:SS
User Management
======================================================================
 Type options, press Enter.
   
2=Edit 
  4=Delete    
5=Display 
 OPT
User 
 
    
Employee Name   
Role
   
Status  Last Login Date    
 ___  
USR00001   
  
Amit Sharma
     
ADM    A
   
   
YYYY/MM/DD
       
 ___  
USR00002   
  
Raj Verma       
EMP    A
   
   
YYYY/MM/DD
         
 ___  
USR00003   
  
Neha Jain       
EMP    I
   
   
YYYY/MM/DD         
 ___  
USR00001     
Amit Sharma
     ADM    A
      YYYY/MM/DD
       
 ___  
USR00002     
Raj Verma       
EMP    A
      YYYY/MM/DD
         
 ___  
USR00003     
Neha Jain       
EMP    I
      YYYY/MM/DD         
 ___  
USR00001     
Amit Sharma
     ADM    A
      YYYY/MM/DD
       
 ___  
USR00002     
Raj Verma       
EMP    A
      YYYY/MM/DD
         
 ___  
USR00003     
Neha Jain       
EMP    I
      YYYY/MM/DD         
 ___  
USR00001     
Amit Sharma
     ADM    A
      YYYY/MM/DD
       
 ___  
USR00002     
Raj Verma       
EMP    A
      YYYY/MM/DD
         
 ___  
USR00003     
Neha Jain       
EMP    I
      YYYY/MM/DD         
======================================================================
 F3=Exit   F5=Refresh   F6=Add   F12=Cancel
======================================================================
Functions
Display list of system users. 
Add new user. 
Edit existing user details. 
Display user information. 
Reset user password. 
View user status and last login date. 
Refresh user list. 
Validations
Option Selection
Option must be 2, 
4, 
5, or 8. 
Invalid option is not allowed. 
5.2.
5
 User Detail
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
User Detail
======================================================================
 
User ID . . . . . . . . : EMP0000
3
Employee Name 
. . . . . . : 
Neha Jain
Password . . . . . . . .: __________
Role . . . . . . . . . .: EMP
Security Question . . . : 04 - What is your 
favourite
 food?
                               F4=Prompt
Security Answer . . . . : ______________________
Status . . . . . . . . .: A
 
======================================================================
 F3=Exit   F8=Save   F12=Cancel
======================================================================
Functions
Add new user information. 
Modify existing user information. 
Display user details. 
Maintain user role and status. 
Maintain user password. 
View user login and creation information. 
Save user details. 
Validations
Mandatory fields cannot be blank. 
User ID must be unique for new users. 
Valid 
role
 and status values must be entered. 
User information is saved only after successful validation. 
System-generated fields cannot be modified manually. 
5.2.
5.1
 Security Question Selection Window
|==========================================================
|
| 
                                         
Select Security Question
                                          
|
|
=========================================================
=
|
|
|
| 
 
Type option, press Enter. 
|
| 
|
| 
 
1=Select 
|
| 
|
| 
 
OPT 
    
ID 
    
Security Question 
|
| 
   
___
   
 01 
   
What is your 
favourite
 color? 
|
|
   
 ___ 
   
02 
   
What is your 
favourite
 teacher's name? 
|
|
   
 ___ 
   
03 
   
What is your birth city? 
|
|
   
 ___ 
   
04 
   
What is your 
favourite
 food? 
|
|
   
 ___ 
   
05 
   
What is your dream job? 
|
| 
|
| 
|
| 
|
|----------------------------------------------------------
------------------------------------ 
|
| F3=Exit 
     
F5=Refresh 
    
Enter=Select 
     
F12=Cancel 
|
|
==========================================================
|
Functions
Display Available Security Questions 
Select Security Question 
Populate Security Question ID 
Return Selected Value to User Management 
Validations
A valid option (
1
) must be entered. 
Only one security question can be selected. 
Selected Security Question ID must exist in 
PFSECQ
. 
An active security question can only be selected. 
If F12 is pressed, no value is returned. 
5.2.
6
 Audit 
Log
 (Subfile)
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
 Date : DD/MM/YYYY     Banking Management System       
Time :
 HH:MM:SS
Audit Inquiry
======================================================================
 User ID . . . . . : __________
 From Date . . . . : __/__/____
 To Date . . . . . : __/__/____             Press Enter to Filter
 OPT    Audit ID     User ID      Action     Date
 ___    AUD00001     ADMIN001     LOGIN      25-06-2026
 ___    AUD00002     EMP00001     CUSTADD    25-06-2026
 ___    AUD00003     EMP00001     DEPOSIT    25-06-2026
 ___    AUD00004     EMP00002     LOANAPR    25-06-2026
 ___    AUD00005     ADMIN001     LOGIN      25-06-2026
 ___    AUD00006     EMP00001     CUSTADD    25-06-2026
 ___    AUD00007     EMP00001     DEPOSIT    25-06-2026
 ___    AUD00008     EMP00002     LOANAPR    25-06-2026
 ___    AUD00009     ADMIN001     LOGIN      25-06-2026
 ___    AUD00010     EMP00001     CUSTADD    25-06-2026
 
======================================================================
 F3=Exit   F5=Refresh   F12=Cancel
======================================================================
Functions
Display audit log records. 
Search audit records by User ID. 
Filter audit records by date range. 
View user activities performed in the system. 
Track login and transaction-related actions. 
Refresh audit log information. 
Validations
Entered User ID must exist in the system. 
From Date must be less than or equal to Date. 
Valid date range must be provided for filtering. 
5.2.
7
 Reports
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
 Date : DD/MM/YYYY    Banking Management System        
Time :
 HH:MM:SS
Report Selection
======================================================================
                    Type Choice, Press Enter
 
1. Customer Report
 
2. Account Report
 
3. Transaction Report
 
4. Loan Report
 
5. Audit Report
 
Selection ===> ___
======================================================================
 F3=Exit
F5=Refresh
 F12=Cancel
======================================================================
Functions
Display available report options. 
Allow selection of report type. 
Generate
 Customer Report. 
Generate Account Report. 
Generate Transaction Report. 
Generate Loan Report. 
Generate Audit Report. 
Validations
Selection cannot be blank. 
Selected option must be valid. 
Report is generated based on the selected option. 
Display error message for invalid selection. 
5.2.
7
.1 Customer Report
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
 Date : DD/MM/YYYY      Banking Management System      
Time :
 HH:MM:SS
Customer Report 
======================================================================
 
 
Cust ID   Customer Name               Status   
From
 Date   
To
 Date
 
--------  --------------------------  ------   -
---------  ----------
 ________
  __________________________  _        __/__/____  __/__/
____
----------------------------------------------------------------------
 Customer ID   Customer Name    Status     Mobile Number   Create Date
----------------------------------------------------------------------
 CST00001      Rahul Singh      
A     
     9876543210      YYYY/MM/DD
 CST00002      Priya Jain       
A     
     9988776655      YYYY/MM/DD
 CST00003      Amit Kumar       
I       
   9123456789      YYYY/MM/DD
 CST00004      Neha Sharma      
A     
     9876501234      YYYY/MM/DD
 CST00005      Mohit Gupta      
A     
     9123456789      YYYY/MM/DD
======================================================================
 F3=Exit   F5=Refresh   F8=
Print  
F12=Cancel ======================================================================
Functions
Filter Customer Records 
Generate Customer Report 
Display Customer Report in Subfile 
Print Customer
 Report 
Refresh Filter Criteria 
Validations
Customer ID must exist, if entered. 
Status must be A (Active) or I (Inactive), if entered. 
From Date must be less than or equal to 
To
 Date. 
Date fields must contain valid dates. 
At least one record must match the filter criteria; otherwise display "No records found." 
Only authorized users (Admin) can access the report. 
Filter fields are optional; blank values indicate All Records for that criterion.
5.2.
7
.2 Account Report
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
 Date : DD/MM/YYYY     
 
Banking Management System     
 Time :
 HH:MM:SS
Account Report 
======================================================================
 
 
Acct
 No    Cust ID    Acct Type   Status   
From
 Date   
To
 Date
 ----------
 --------   ---------   ------   -
---------  ----------
 
__________ ________   _____       _        __/__/____  __/_
_/____
----------------------------------------------------------------------
 Account No   Customer ID   Type    Status   Balance     Open Date
----------------------------------------------------------------------
 ACC00001     CST00001      SAV     A        25000.00    YYYY/MM/DD
 ACC00002     CST00002      CUR     A        50000.00    YYYY/MM/DD
 ACC00003     CST00003      SAV     C        12000.00    YYYY/MM/DD
======================================================================
 F3=Exit   F5=Refresh   F8=Print   F12=Cancel
======================================================================
Functions
Filter Account Records 
Generate Account Report 
Display Account Report 
Print Account Report 
Refresh Filter Criteria 
Validations
Account Number must exist, if entered. 
Customer ID must exist, if entered. 
Account Type must be valid. 
Status must be A/C. 
From Date ≤ To Date. 
Display "No records found" if no matching records. 
5.2.
7
.3 Transaction Report
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
 Date : DD/MM/YYYY      Banking Management System      Time : HH:MM:SS
Transaction Report 
======================================================================
 Tran ID    Acct No    Tran Type   
From
 Date   
To
 Date
 --------
   --------   ---------   ---------- 
 ----------
 ________ 
  ________   _____       __/__/____  __/__/__
__
----------------------------------------------------------------------
 Tran ID    Account No   Type     Amount      Date
----------------------------------------------------------------------
 TRN00001   ACC00001     DEP      5000.00     YYYY/MM/DD
 TRN00002   ACC00001     WDR      1000.00     YYYY/MM/DD
 TRN00003   ACC00002     TRF      7000.00     YYYY/MM/DD
======================================================================
 F3=Exit   F5=Refresh   F8=Print   F12=Cancel
======================================================================
Functions
Filter Transaction Records 
Generate Transaction Report 
Display Transaction Report 
Print Transaction Report 
Refresh Filter Criteria 
Validations
Transaction ID must exist, if entered. 
Account Number must exist, if entered. 
Transaction Type must be valid (DEP/WDR/TRF). 
From Date ≤ To Date. 
Display "No records found" if no matching records. 
5.2.
7
.4 Loan Report
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
 Date : DD/MM/YYYY       Banking Management System     Time : HH:MM:SS
Loan Report 
======================================================================
 Loan ID    Cust ID    Loan Type   Status   
From
 Date   
To
 Date
 --------
   --------   ---------   ------   -
---------  ----------
 ________
   ________   _____       _        __/__/____  _
_/__/____
----------------------------------------------------------------------
 Loan ID    Customer ID   Type    Status     Loan Amount
----------------------------------------------------------------------
 LON00001   CST00001      HOME    Approved   500000.00
 LON00002   CST00002      CAR     Pending    300000.00
 LON00003   CST00003      EDU     Closed     200000.00
======================================================================
 F3=Exit   F5=Refresh   F8=Print   F12=Cancel
======================================================================
Functions
Filter Loan Records 
Generate Loan Report 
Display Loan Report 
Print Loan Report 
Refresh Filter Criteria 
Validations
Loan ID must exist, if entered. 
Customer ID must exist, if entered. 
Loan Type must be valid. 
Loan Status must be valid. 
From Date ≤ To Date. 
Display "No records found" if no matching records. 
5.2.
7
.5 Audit Report
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
 Date : DD/MM/YYYY      Banking Management System      Time : HH:MM:SS
Audit Report 
======================================================================
 User ID    Action      Result   
From
 Date   
To
 Date
 --------   ----------
  ------   ----------  
----------
 ________ 
  __________  _        __/__/____  __/__/__
__
----------------------------------------------------------------------
 Audit ID   User ID    Action      Result   Audit Date
----------------------------------------------------------------------
 AUD00001   ADMIN001   LOGIN       S        YYYY/MM/DD
 AUD00002   EMP00001   CUSTADD     S        YYYY/MM/DD
 AUD00003   EMP00002   DEPOSIT     S        YYYY/MM/DD
======================================================================
 F3=Exit   F5=Refresh   F8=Print   F12=Cancel
======================================================================
Functions
Filter Audit Records 
Generate Audit Report 
Display Audit Report 
Print Audit Report 
Refresh Filter Criteria 
Validations
User ID must exist, if entered. 
Action must be valid, if entered. 
Result must be S/F, if entered. 
From Date ≤ To Date. 
Display "No records found" if no matching records. 
5.3 
Bank Officer 
Module
5.3.1 
Bank Officer
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
Date : DD/MM/YYYY     Banking Management System        Time : HH:MM:SS
 
Name
: 
NNNNNN
N   
       
   
Bank Officer 
Menu
======================================================================
                    Type Choice, Press Enter
                     1. Customer Management
 
                     2. Account Management
 
                     3.
 
Loan Management
 
                     
4
. Customer Inquiry
                    90. Logout
 Selection ===> ___
======================================================================
 F3=Exit  
  
 F5=Refresh  
   F8=New Account Setup   
======================================================================
Functions
Display employee menu options. 
Allow navigation to Customer Management. 
Allow navigation to Account Management. 
Allow navigation to Transaction Processing. 
Allow navigation to Loan Management. 
Allow navigation to Customer Inquiry. 
Allow 
employee
 to 
logout
 from the system. 
Customer Onboarding (Customer → Account → Initial Deposit)
.
Validations
Selection cannot be blank. 
Selected option must be valid. 
Employee
 can access only authorized modules. 
Display error message for invalid selection. 
Logout returns the user to the Login Screen. 
Customer Onboarding is allowed only for new customer registration. 
5.3.2 Customer Management (Subfile)
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
Date : DD/MM/YYYY    Banking Management System       Time  : HH:MM:SS
Customer Management
======================================================================
 Type options, press Enter.
   2=Edit    4=
Inactive
    5=Display
 OPT  Cust ID     Customer Name         Mobile
 ___  CST00001    Rahul Singh           9876543210
 ___  CST00002    Priya Jain            9988776655
 ___  CST00003    Mohit Gupta           9123456789
 ___  CST00001    Rahul Singh           9876543210
 ___  CST00002    Priya Jain            9988776655
 ___  CST00003    Mohit Gupta           9123456789
 ___  CST00001    Rahul Singh           9876543210
 ___  CST00002    Priya Jain            9988776655
 ___  CST00003    Mohit Gupta           9123456789
 ___  CST00001    Rahul Singh           9876543210
 ___  CST00002    Priya Jain            9988776655
 ___  CST00003    Mohit Gupta           9123456789
======================================================================
 F3=Exit   F5=Refresh   F6=Add   F12=Cancel
======================================================================
Functions
Add New Customer 
Search Customer 
Edit Customer Details 
Delete Customer 
Display Customer Information 
Validations
Customer ID must exist for Edit, Delete, and Display. 
Customer cannot be deleted if one or more active accounts exist. 
Customer Name is mandatory while creating a customer. 
Mobile Number must be unique and valid. 
Aadhaar Number must be unique. 
Option entered must be valid (2, 4, or 5). 
5.3.3 Customer Detail Screen
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
Customer Maintenance
======================================================================
         
                  Customer ID . . . . : CST00001
         
                  Customer Name . . . : Rahul Singh
         
                  Mobile Number . . . : 9876543210
         
                  Email Address . . . : rahul@gmail.com
         
                  Aadhaar Number  . . : 123456789012
         
                  Address . . . . . . : Jaipur Rajasthan
         
                  Status  . . . . . . : A
======================================================================
 F3=Exit   F5=Refresh   F6=Save   F12=Cancel
======================================================================
 
Functions
Add new customer information. 
Modify existing customer details. 
Display customer information. 
Maintain customer contact details. 
Maintain customer address information. 
Maintain customer status. 
Save customer details. 
Validations
Mandatory customer information must be entered. 
Customer ID must be unique for new customers. 
Valid customer status must be entered. 
Customer details are saved only after successful validation. 
5.3.
4
 Account Management (Subfile)
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
Date : DD/MM/YYYY    Banking Management System       Time  : HH:MM:SS
Account Management
======================================================================
 Type options, press Enter.
   2=Edit    4=Close    5=Display
 OPT  Acct No     Cust ID     Type     Balance
 ___  ACC00001    CST00001    SAV      25000.00
 ___  ACC00002    CST00002    CUR      50000.00
 ___  ACC00003    CST00003    SAV      25000.00
 ___  ACC00004    CST00004    CUR      50000.00
 ___  ACC00005    CST00005    SAV      25000.00
 ___  ACC00006    CST00006    CUR      50000.00
 ___  ACC00007    CST00007    SAV      25000.00
 ___  ACC00008    CST00008    CUR      50000.00
 ___  ACC00009    CST00001    SAV      25000.00
 ___  ACC00010    CST00010    CUR      50000.00
 ___  ACC00011    CST00011    SAV      25000.00
 ___  ACC00012    CST00012    CUR      50000.00
 ___  ACC00013    CST00013    SAV      25000.00
 ___  ACC00014    CST00014    CUR      50000.00
======================================================================
 F3=Exit   F5=Refresh   F6=Open Acct   F12=Cancel
======================================================================
Functions
Display list of customer accounts. 
Open new account. 
Edit account information. 
Close customer account. 
Display account details. 
View account balance information. 
Refresh account list. 
Validations
Account record must exist for Edit, Close, and Display operations. 
Customer
 must exist before opening an account. 
Account Number must be unique. 
Mandatory account information must be entered. 
Account data is processed only after successful validation. 
5.3.5 Account Detail Screen
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
Account Maintenance
======================================================================
 
                                 
Account No . . . . : ACC00001
 
                                 
Customer ID
.
 . . . : CST00001
 
                                 
Account Type
 .
 . . : SAV
 
                                 
Opening Amount
 .
 . : 25000.00
 
                                 
Current Balance
. 
. : 25000.00
 
                                 
Status . . . . .
 .
 : A
======================================================================
F3=Exit F5=Refresh F6=Save F12=Cancel
======================================================================
Functions
Open
 new customer account. 
Modify existing account information. 
Display account details. 
Maintain account type information. 
Maintain account status. 
View opening amount and current balance. 
Save account details. 
Validations
Customer must exist before account creation. 
Account Number must be unique for new accounts. 
Mandatory account information must be entered. 
Valid account type and status must be selected. 
Account details are saved only after successful validation. 
5.3.67Loan Management (Subfile)
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
Date : DD/MM/YYYY    Banking Management System       Time  : HH:MM:SS
Loan Management
======================================================================
 Type options, press Enter.
   2=Edit    5=Display
 OPT  Loan ID     Cust ID     Type     Status
 ___  LON00001    CST00001    HML      APR
 ___  LON00002    CST00002    CAR      PEN
 ___  LON00003    CST00003    HML      APR
 ___  LON00004    CST00004    CAR      PEN
 ___  LON00005    CST00005    HML      APR
 ___  LON00006    CST00006    CAR      PEN
 ___  LON00007    CST00007    HML      APR
 ___  LON00008    CST00008    CAR      PEN
 ___  LON00009    CST00009    HML      APR
 ___  LON00010    CST00010    CAR      PEN
 ___  LON00011    CST00011    HML      APR
 ___  LON00012    CST00012    CAR      PEN
======================================================================
 F3=Exit   F5=Refresh   F6=Apply Loan   F12=Cancel
======================================================================
Functions
Display list of customer loans. 
Apply for new loan. 
Edit loan information. 
Display loan details. 
View loan type and status. 
Track loan applications. 
Refresh loan list. 
Validations
Loan 
record
 must exist for Edit and Display operations. 
Customer must exist before loan application. 
Loan ID must be unique. 
Mandatory loan information must be entered. 
Loan data is processed only after successful validation. 
5.3.8 Loan Detail Screen
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
 Loan Maintenance
======================================================================
                 Loan ID . . . . . : LON00001
 
                 Customer ID . . . : CST00001
                 
                 Loan Type . . . . : HML
                 
                 Loan Amount . . . : 500000.00
                 Interest Rate . . : 8.50
                  
                 Tenure(Months)  . : 60
 
                 EMI Amount  . . . : 8333.33
                 
                 EMI Paid. . . . . : 04
 
                 Outstanding Amt . : 466666.68
                 
                 Loan Status . . . : A
======================================================================
 F3=Exit   F5=Refresh   F6=Save   F12=Cancel
======================================================================
Functions
Apply for new loan. 
Modify existing loan information. 
Display loan details. 
Maintain loan type and loan amount. 
Maintain loan tenure and interest rate. 
View EMI and outstanding balance details. 
Maintain loan status. 
Save loan details. 
Validations
Customer must exist before loan creation. 
Loan ID must be unique for new loans. 
Mandatory loan information must be entered. 
Valid loan type and status must be selected. 
Loan details are saved only after successful validation. 
5.3.
9
 Customer Inquiry 
 
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
Date : DD/MM/YYYY    Banking Management System       Time  : HH:MM:SS
Customer Inquiry
======================================================================
Customer ID . . . . : ________         
                                       Or
Account Number . . : ____________
                                       Press Enter 
To
 Fetch  
----------------------------------------------------------------------
Customer Name . . : ______________________________
Mobile Number . . : __________
Email Address . . : ______________________________
Account Type . . : _____
Account Status . : _
Current Balance . : _____________
Loan ID . . . . . : ________
Loan Status . . . : _
Outstanding Amt . : _____________
======================================================================
F3=Exit 
  
F5=Refresh 
  
F12=Cancel
======================================================================
Functions
Search customer information using Customer ID or Account Number. 
Retrieve customer profile details. 
Display customer contact information. 
Display account details and current balance. 
Display loan information and outstanding amount. 
Provide consolidated customer information on a single screen. 
 
Validations
Customer ID or Account Number must be entered. 
Entered Customer ID or Account Number must exist. 
Customer information is displayed only after successful validation. 
Inquiry is limited to authorized users. 
Retrieved information must be current and accurate. 
5.4 
Cashier 
Module
5.3.1 Cashier Menu
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
Date : DD/MM/YYYY     Banking Management System        Time : HH:MM:SS
 Name: NNNNNNN             
Cashier 
Menu
======================================================================
                    Type Choice, Press Enter
                     1. 
Deposit Money
 
                     2. 
Withdraw Money
 
                     3. 
Customer Inquiry
                    90. Logout
 Selection ===> ___
======================================================================
 F3=Exit     F5=Refresh    
======================================================================
Deposit Screen
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
Deposit 
======================================================================
                    Transaction ID . . : TRN00001
                    Account Number . . : ________
                    Customer ID. . . . : ________
                    Customer Name . . .: ________
                    Current Balance . .: ________
                    Deposit Amount . . : ________
======================================================================
 F3=Exit   F5=Refresh   F6=Process   F12=Cancel
======================================================================
Functions
Perform deposit transaction. 
Retrieve customer account information. 
Display current account balance. 
Accept deposit amount. 
Update account balance after successful deposit. 
Generate transaction record. 
Validations
Account Number must exist. 
Customer must be associated with the selected account. 
Account
 must be active. 
Deposit amount must be greater than zero. 
Transaction is processed only after successful validation. 
Updated balance is calculated automatically. 
Withdrawal Screen
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
Withdrawal 
======================================================================
                    Transaction ID . . : TRN00001
                    Account Number . . : ________
                    Customer ID. . . . : ________
                    Customer Name . . .: ________
                    Current Balance . .: ________
                    
Withdrawal 
Amount .: _________
======================================================================
 F3=Exit   F5=Refresh   F6=Process   F12=Cancel
======================================================================
Functions
Perform withdrawal transaction. 
Retrieve customer account information. 
Display current account balance. 
Accept withdrawal amount. 
Update account balance after successful withdrawal. 
Generate transaction record. 
Validations
Account Number must exist. 
Customer must be associated with the selected account. 
Account
 must be active. 
Withdrawal amount must be greater than zero. 
Sufficient balance must be available in the account. 
Transaction is processed only after successful validation. 
Fund Transfer Screen
1234567890123456789012345678901234567890123456789012345678901234567890
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
0
1
2
3
4
5
6
7
8
9
======================================================================
 Fund Transfer
======================================================================
               Transaction ID . . : TRN00001
               
From Account No . .: ACC00001
               
From Balance . . . : ___________
               
To Account No. . . : ACC00002
               Beneficiary Name . : ___________
               
Transfer Amount. . : ___________
======================================================================
 F3=Exit   F5=Refresh   F6=Transfer   F12=Cancel
======================================================================
Functions
Transfer funds between accounts. 
Retrieve source account information. 
Retrieve beneficiary account information. 
Display source account balance. 
Accept transfer amount. 
Update source and beneficiary account balances. 
Generate transaction record. 
Validations
Source and beneficiary accounts must exist. 
Source account and beneficiary account cannot be the same. 
Both accounts must be active. 
Transfer amount must be greater than zero. 
Sufficient balance must be available in the source account. 
Transaction is processed only after successful validation. 