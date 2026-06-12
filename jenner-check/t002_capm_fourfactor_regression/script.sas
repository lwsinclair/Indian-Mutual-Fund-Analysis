/* Derived from India Mutual Step-1 2017-10-08.sas
   Point 4 (B): Return Analysis using CAPM and 4-factor regressions
   Runs PROC REG with two models (CAPM, Carhart 4-factor)
   and extracts the alpha (intercept) and its t-statistic. */

/* Portfolio-level stats: mean excess return, Sharpe ratio */
proc sql;
  create table largecap_bob33 as
  select distinct
    count(distinct secid)               as nfunds,
    mean(sexfundret)                    as mean_ret,
    std(sexfundret)                     as std_ret,
    median(sexfundret)                  as median_ret,
    min(sexfundret)                     as min_ret,
    max(sexfundret)                     as max_ret,
    mean(sexfundret) / std(sexfundret)  as sharpe_ratio,
    1 as id
  from largecap_annual;
quit;

/* CAPM and Carhart 4-factor alpha estimation */
proc reg data=largecap_annual noprint tableout outest=largecap_alpha;
  model sexfundret = sexmktret;             /* CAPM */
  model sexfundret = sexmktret ssmb shml swml; /* 4-factor */
quit;

data largecap_alpha;
  set largecap_alpha;
  where _Type_ in ('PARMS','T');
  keep _model_ _Type_ Intercept;
  rename Intercept = Alpha;
  rename _Type_ = Stat;
run;

data largecap_alpha;
  set largecap_alpha;
  nrow = _N_;
run;

proc transpose data=largecap_alpha out=largecap_alpha;
  id nrow;
  var Alpha;
run;

data largecap_alpha;
  set largecap_alpha;
  id = 1;
  rename _1 = CAPM_Alpha;
  rename _2 = Tstat_CAPM_Alpha;
  rename _3 = Four_factor_Alpha;
  rename _4 = Tstat_Four_factor_Alpha;
  drop _NAME_ _LABEL_;
run;

proc sql;
  create table largecap_results as
  select distinct a.*, b.*
  from largecap_bob33 as a, largecap_alpha as b
  where a.id = b.id;
quit;

proc print data=largecap_results;
  title 'Large-cap Funds: Performance Summary with Alpha Estimates';
run;
