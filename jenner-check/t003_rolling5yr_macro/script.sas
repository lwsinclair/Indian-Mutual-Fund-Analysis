/* Derived from India Mutual Step-2 2017-10-08.sas
   Point 4 (B): Rolling 5-year analysis using %doit macro
   Iterates across starting years, computes summary stats and
   CAPM/4-factor alpha for each 5-year window, then appends
   results to a cumulative output dataset. */

options symbolgen;
%macro doit;
%do i=2002 %to 2004;

proc sql;
  create table largecap_window as
  select * from largecap
  where year>=&i and year<=&i+4;
quit;

proc sql;
  create table window_stats as
  select distinct
    count(distinct secid)               as nfunds,
    mean(sexfundret)                    as mean_ret,
    std(sexfundret)                     as std_ret,
    median(sexfundret)                  as median_ret,
    min(sexfundret)                     as min_ret,
    max(sexfundret)                     as max_ret,
    mean(sexfundret) / std(sexfundret)  as sharpe_ratio,
    1                                   as id
  from largecap_window;
quit;

proc reg data=largecap_window noprint tableout outest=window_alpha;
  model sexfundret = sexmktret;
  model sexfundret = sexmktret ssmb shml swml;
quit;

data window_alpha;
  set window_alpha;
  where _Type_ in ('PARMS','T');
  keep _model_ _Type_ Intercept;
  rename Intercept = Alpha;
  rename _Type_ = Stat;
run;

data window_alpha;
  set window_alpha;
  nrow = _N_;
run;

proc transpose data=window_alpha out=window_alpha;
  id nrow;
  var Alpha;
run;

data window_alpha;
  set window_alpha;
  id = 1;
  rename _1 = CAPM_Alpha;
  rename _2 = Tstat_CAPM_Alpha;
  rename _3 = Four_factor_Alpha;
  rename _4 = Tstat_Four_factor_Alpha;
  drop _NAME_ _LABEL_;
run;

proc sql;
  create table window_result as
  select distinct a.*, b.*
  from window_stats as a, window_alpha as b
  where a.id = b.id;
quit;

data window_result;
  set window_result;
  year = &i+4;
  drop _NAME_ id;
run;

proc append data=window_result base=rolling_results; run;

%end;
%mend doit;
%doit

proc print data=rolling_results;
  title 'Rolling 5-year Window Performance: CAPM and 4-Factor Alpha';
run;
