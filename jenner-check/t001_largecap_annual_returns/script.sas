/* Derived from India Mutual Step-1 2017-10-08.sas
   Point 3(3): Annual Returns Analysis for Large-cap Funds
   Computes annual aggregates (sum of monthly returns,
   factor means) and year-level statistics. */

/* Aggregate monthly data to annual by fund */
proc sql;
  create table largecap_annual as
  select distinct fundid, secid, year,
    sum(ret)        as sfundret,
    mean(smb)       as ssmb,
    mean(hml)       as shml,
    mean(wml)       as swml,
    sum(exfundret)  as sexfundret,
    sum(exmktret)   as sexmktret,
    sum(rf)         as rf_annual
  from largecap
  group by year, secid
  having count(distinct month)=12;
quit;

proc sort data=largecap_annual; by year sfundret; run;

data largecap_annual;
  set largecap_annual;
  if sfundret=0 then delete;
run;

/* Year-level summary: fund count, return stats */
proc sql;
  create table largecap_bob33 as
  select distinct year,
    count(distinct fundid)  as nfunds,
    count(distinct secid)   as nsecids,
    mean(sfundret)          as mean_ret,
    median(sfundret)        as median_ret,
    min(sfundret)           as min_ret,
    max(sfundret)           as max_ret
  from largecap_annual
  group by year;
quit;

proc print data=largecap_bob33;
  title 'Large-cap Fund Annual Return Summary';
run;

proc print data=largecap_annual;
  title 'Large-cap Annual Fund Returns';
run;
