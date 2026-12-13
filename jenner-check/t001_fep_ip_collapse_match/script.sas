/* Mock tables standing in for the Oracle schemas pme_reports / pme_bho, same column names as the query uses */
libname PME_BHO ".";
libname PME_DAT ".";
libname Fep_ip ".";

data PME_DAT.FEP_COHORT_2013_19;
  length RECIPIENT_ID_1010 $8;
  input RECIPIENT_ID_1010 $;
  datalines;
AC04554H
BB10001A
CC20002B
DD30003C
;
run;

data PME_BHO.ip_collapse_2010_cur;
  length RECIPIENT_ID $8 INPT_TYPE $10;
  input RECIPIENT_ID $ INPT_TYPE $ d1 : date9. d2 : date9.;
  date_inpt_beg = dhms(d1,0,0,0);
  date_inpt_end = dhms(d2,0,0,0);
  format date_inpt_beg date_inpt_end datetime20.;
  drop d1 d2;
  datalines;
AC04554H MH_28 05MAR2013 12MAR2013
AC04554H MH_SPC 10JUN2014 20JUN2014
AC04554H NON-BH 01JAN2012 05JAN2012
BB10001A SUD_Detox 15FEB2015 18FEB2015
BB10001A SUD_ZGen 01AUG2016 09AUG2016
CC20002B NON-BH 11NOV2017 14NOV2017
CC20002B OTHER 11NOV2018 14NOV2018
ZZ99999Z MH_31 01JAN2014 03JAN2014
;
run;

/* ---- Original program ---- */
proc sql;
CREATE TABLE Fep_ip.FEP_cohort_IP_Collapse_match AS
SELECT A.RECIPIENT_ID_1010, B.date_inpt_beg, B.date_inpt_end, B.inpt_type, (CASE 
		WHEN B.INPT_TYPE IN ('MH_28','MH_31','MH_OTH','MH_SPC') THEN 'Psych Inpatient'
		WHEN B.INPT_TYPE IN ('NON-BH') THEN 'Non-BH Inpatient'
		WHEN B.INPT_TYPE IN ('SUD_Detox','SUD_Rehab') THEN 'SUD Inpatient'
		WHEN B.INPT_TYPE IN ('SUD_ZGen') THEN 'BH Inpatient'
		ELSE ''
		END
        ) as SERV_GRP2,(CASE 
		WHEN B.INPT_TYPE IN ('MH_SPC') THEN 1
		ELSE .
		END) as FLAG_MH_SPC
FROM PME_dat.FEP_COHORT_2013_19 A LEFT JOIN pme_bho.ip_collapse_2010_cur B
ON A.RECIPIENT_ID_1010=B.RECIPIENT_ID
WHERE YEAR(DATEPART(DATE_INPT_BEG))>=2013 AND
      B.INPT_TYPE IN ('MH_28','MH_31','MH_OTH','MH_SPC','NON-BH','SUD_Detox','SUD_Rehab','SUD_ZGen')
ORDER BY A.RECIPIENT_ID_1010, B.date_inpt_beg, B.date_inpt_end;
quit;

proc sql;
select * from pme_bho.ip_collapse_2010_cur
where recipient_id in ('AC04554H')
order by date_inpt_beg;
quit;

proc sql;
select distinct(SERV_GRP2) from 
Fep_ip.FEP_cohort_IP_Collapse_match
;
quit;

proc sql;
select * from 
Fep_ip.FEP_cohort_IP_Collapse_match
where recipient_id_1010 in ('AC04554H')
;
quit;
