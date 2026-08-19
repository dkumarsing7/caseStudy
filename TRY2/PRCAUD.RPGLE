      *================================================================
      * Copybook: PRCAUD
      * Description: Prototypes for Audit Service Program (AUDSRV)
      *================================================================

     D AudSflData_t    DS                  QUALIFIED TEMPLATE
     D   AudId                        8A
     D   UsrId                        8A
     D   Action                      10A
     D   EntKey                       8A
     D   OldVal                      25A
     D   NewVal                      25A
     D   Result                       1A
     D   AudDate                       D
     D   AudTime                       T

     D GetAudSflData   PR            10I 0
     D  OutArray                           LIKEDS(AudSflData_t) DIM(9999)
     D  InpUsrId                      8A   CONST OPTIONS(*NOPASS)
     D  InpFrDate                      D   CONST OPTIONS(*NOPASS)
     D  InpToDate                      D   CONST OPTIONS(*NOPASS)
     D  InpResult                     1A   CONST OPTIONS(*NOPASS)
     D  InpEntKey                     8A   CONST OPTIONS(*NOPASS)
     D  InpAct                       10A   CONST OPTIONS(*NOPASS)
     D  InpAudId                      8A   CONST OPTIONS(*NOPASS)

     D WriteAudit      PR
     D  InUsrId                       8A   CONST
     D  InAction                     10A   CONST
     D  InEntKey                      8A   CONST
     D  InOldVal                     25A   CONST
     D  InNewVal                     25A   CONST
     D  InResult                      1A   CONST



