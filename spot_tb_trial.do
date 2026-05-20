gen mtb = BacveMTBDetectedBve
gen af_tb = AllformCases
gen ep_tb = ExtraPulmonary
gen rr_tb = RRdiagnosed


sort Distance_Category
by Distance_Category: sum mtb
by Distance_Category: sum AllformCases
sort ITTControl
by ITTControl : sum mtb
sort  IntentiontoTreatITT
by IntentiontoTreatITT : sum mtb


*Labeling values*
label define intervention 1 "Intervention" 0 "Control"

encode ITTControl, gen (itt)
tab itt
gen intention_to_treat = 0 if itt ==1
replace intention_to_treat = 1 if itt ==2
label values intention_to_treat intervention
codebook intention_to_treat


encode IntentiontoTreatITT , gen (pp)
codebook pp
gen per_protocol = 1 if pp ==2
replace per_protocol = 0 if intention_to_treat ==0
label values per_protocol intervention
codebook per_protocol


encode Distance_Category, gen (validated_pp)
codebook validated_pp
gen validated_per_protocol = 1 if validated_pp==1
replace validated_per_protocol = 0 if intention_to_treat ==0
label values validated_per_protocol intervention

*Summary of totals in each analysis
tab intention_to_treat
tab per_protocol
tab validated_per_protocol

*Making positive symptoms variable
gen symp_pos = TotalPresumptive - CAD4TB_Abnorma


**Summary of care cascade--Overall, Control & Intervention Groups

total NumofPeopleattendedcamp 
total TotalXrays 
total CAD4TB_Abnormal 
total CAD4TB_Normal 
total TotalPresumptive  
total TotalXpertTestDone  
total mtb 
total af_tb 
total ep_tb 
total rr_tb

total NumofPeopleattendedcamp TotalXrays CAD4TB_Abnormal symp_pos TotalPresumptive  TotalXpertTestDone  mtb af_tb ep_tb rr_tb 


total NumofPeopleattendedcamp TotalXrays CAD4TB_Abnormal symp_pos TotalPresumptive  TotalXpertTestDone  mtb af_tb ep_tb rr_tb if intention_to_treat ==0

total NumofPeopleattendedcamp TotalXrays CAD4TB_Abnormal symp_pos TotalPresumptive  TotalXpertTestDone  mtb af_tb ep_tb rr_tb if intention_to_treat ==1

total NumofPeopleattendedcamp TotalXrays CAD4TB_Abnormal symp_pos TotalPresumptive  TotalXpertTestDone  mtb af_tb ep_tb rr_tb if per_protocol ==1

total NumofPeopleattendedcamp TotalXrays CAD4TB_Abnormal symp_pos TotalPresumptive  TotalXpertTestDone  mtb af_tb ep_tb rr_tb if validated_per_protocol ==1



*T-Tests comparisons for Cascade by Control & Intervention

ttest NumofPeopleattendedcamp, by( intention_to_treat)
ttest TotalXrays, by( intention_to_treat)
ttest CAD4TB_Abnormal, by( intention_to_treat)
ttest CAD4TB_Normal, by( intention_to_treat)
ttest TotalPresumptive, by( intention_to_treat)
ttest TotalXpertTestDone, by( intention_to_treat)
ttest NumofPeopleattendedcamp, by( intention_to_treat)
ttest mtb, by( intention_to_treat)
ttest af_tb, by( intention_to_treat)
ttest ep_tb, by( intention_to_treat)
ttest rr_tb, by( intention_to_treat)
ttest symp_pos, by( intention_to_treat)

ttest NumofPeopleattendedcamp, by (validated_per_protocol)
ttest TotalXrays, by (validated_per_protocol)
ttest CAD4TB_Abnormal, by (validated_per_protocol)
ttest CAD4TB_Normal, by (validated_per_protocol)
ttest TotalPresumptive, by (validated_per_protocol)
ttest TotalXpertTestDone, by (validated_per_protocol)
ttest NumofPeopleattendedcamp, by (validated_per_protocol)
ttest mtb, by (validated_per_protocol)
ttest af_tb, by (validated_per_protocol)
ttest ep_tb, by (validated_per_protocol)
ttest rr_tb, by (validated_per_protocol)
ttest symp_pos, by( intention_to_treat)

*Summary of TB Patient Type by Intervention vs Control

sort intention_to_treat
by intention_to_treat: sum mtb
by intention_to_treat: sum af_tb
by intention_to_treat: sum ep_tb
by intention_to_treat: sum rr_tb
bysort intention_to_treat: sum symp_pos, detail

sort per_protocol
by per_protocol: sum mtb
by per_protocol: sum af_tb
by per_protocol: sum ep_tb
by per_protocol: sum rr_tb

sort validated_per_protocol
by validated_per_protocol: sum mtb
by validated_per_protocol: sum af_tb
by validated_per_protocol: sum ep_tb
by validated_per_protocol: sum rr_tb

*Making date variable in Stata
gen date_month = date(DateMMYYYY, "MY")
gen month_date = mofd(date_month)
format month_date %tm


sort month_date
tab month_date intention_to_treat


**Developing codes for provinces

encode Province, gen (prov)
gen province2 = 0 if prov ==4
replace province2=0 if prov==3
replace province2=1 if prov==1
replace province2=2 if prov==2
replace province2=3 if prov==5
tab province2
label define province 0 "Punjab" 1 "Baluchistan" 2 "KPK" 3 "Sindh"
label values province2 province
codebook province2

*Summary of outcomes by province2

sort province2
by province2: sum mtb
by province2: sum af_tb
by province2: sum rr_tb

*Bar chart of mean mtb by province2

graph bar mtb, over (province2, sort (1) label(angle(45) labsize(medium)))
graph save province_mtb.gph, replace
graph export province_mtb.png,replace

*Outcomes by province & Analysis type

sort intention_to_treat
by intention_to_treat: sum mtb if province2==0
by intention_to_treat: sum mtb if province2==1
by intention_to_treat: sum mtb if province2==2
by intention_to_treat: sum mtb if province2==3


by intention_to_treat: sum af_tb if province2==0
by intention_to_treat: sum af_tb if province2==1
by intention_to_treat: sum af_tb if province2==2
by intention_to_treat: sum af_tb if province2==3

sort validated_per_protocol
by validated_per_protocol: sum mtb if province2==0
by validated_per_protocol: sum mtb if province2==1
by validated_per_protocol: sum mtb if province2==2
by validated_per_protocol: sum mtb if province2==3

by validated_per_protocol: sum af_tb if province2==0
by validated_per_protocol: sum af_tb if province2==1
by validated_per_protocol: sum af_tb if province2==2
by validated_per_protocol: sum af_tb if province2==3


*Creating districts and mean of mtb per district with all months 

encode District, gen (district2)
sort district2
label list district2
replace district2 = 80 if district2==79
replace district2 = 42 if district2==38

bysort district2: egen mean_mtb_district = mean(mtb)
sum mean_mtb_district, detail


*Bar chart of mean mtb overall by districts
graph bar mtb, over (district2, sort (1) label(angle(45) labsize(tiny)))
graph save district_mtb.gph, replace
graph export district_mtb.png,replace


graph bar mtb if date_month==23223 | date_month ==23254, over (district2, sort (1) label(angle(45) labsize(tiny)))
graph save district_mtb_baseline_months.gph, replace
graph export district_mtb_baseline_months.png,replace



gen mtb_district_level = 0 if mean_mtb_district <0.5
replace mtb_district_level = 1 if mean_mtb_district >0.5 & mean_mtb_district<1
replace mtb_district_level = 1 if mean_mtb_district ==0.5
replace mtb_district_level = 2 if mean_mtb_district >1
replace mtb_district_level = 2 if mean_mtb_district ==1
tab mtb_district_level

*Sub-group analysis of Outcomes by Analysis type | District Rates Categorization
sort intention_to_treat
by intention_to_treat: sum mtb if mtb_district_level==0
by intention_to_treat: sum mtb if mtb_district_level==1
by intention_to_treat: sum mtb if mtb_district_level==2


sort validated_per_protocol
by validated_per_protocol: sum mtb if mtb_district_level==0
by validated_per_protocol: sum mtb if mtb_district_level==1
by validated_per_protocol: sum mtb if mtb_district_level==2


*Numeric van variables
encode VanNum, gen(van)

*Variability at van level in MTB

graph bar mtb, over (van, sort (1) label(angle(45) labsize(tiny))) ytitle ("Mean B+ TB Yield Per Camp") title ("Variation between Van-Teams in Bacteriologically Confirmed TB Yields")
graph save van_mtb.gph, replace
graph export van_mtb.png,replace

*Main Regression results**

*Making log X-rays for offset variable to analyze per population screened outcome
gen log_xrays = log(TotalXrays)

*Regression of Intention to Treat Primary Outcomes with Month as fixed effect & district as random effect
menbreg mtb intention_to_treat i.month_date || district2:, irr
estimates store camp_positivity_yield

menbreg mtb intention_to_treat i.month_date, offset(log_xrays) || district2:, irr
estimates store camp_positivity_rate

mepoisson af_tb intention_to_treat i.month_date || district2:, irr
estimates store camp_all_forms_yield

mepoisson af_tb intention_to_treat i.month_date, offset(log_xrays) || district2:, irr
estimates store camp_all_forms_rate

coefplot camp_positivity_yield camp_positivity_rate camp_all_forms_yield camp_all_forms_rate, keep (intention_to_treat) eform (intention_to_treat) title ("Intention to Treat Analysis") xline(1, lcolor (gs10) lpattern(dash)) ylabel ("") xtitle ("Incidence Rate Ratios") xlabel(0 0.5 1 1.5 2) mlabel format(%3.2f) mlabposition(12) mlabgap(*2) legend(label(2 "Camp Positivity Yield") label(4 "Camp Positivity Rate") label(6 "Camp All Forms Yield") label(8 "Camp All Forms Rate")) 
graph save intention_to_treat_outcomes.gph, replace
graph export intention_to_treat_outcomes.png,replace




*Regression of Validated Per Protcol Primary Outcomes with Month as fixed effect & VAN as random effect
menbreg mtb validated_per_protocol i.month_date,|| van:, irr
estimates store camp_positivity_yield

menbreg mtb validated_per_protocol i.month_date, offset(log_xrays) || van:, irr
estimates store camp_positivity_rate


mepoisson af_tb validated_per_protocol i.month_date,|| van:, irr
estimates store camp_all_forms_yield

mepoisson af_tb validated_per_protocol i.month_date, offset(log_xrays) || van:, irr
estimates store camp_all_forms_rate

coefplot camp_positivity_yield camp_positivity_rate camp_all_forms_yield camp_all_forms_rate, keep (validated_per_protocol) eform (validated_per_protocol) title ("Validated Per Protocol Analysis") xline(1, lcolor (gs10) lpattern(dash)) ylabel ("") xtitle ("Incidence Rate Ratios") xlabel(0 0.5 1 1.5 2) mlabel format(%3.2f) mlabposition(12) mlabgap(*2) legend(label(2 "Camp Positivity Yield") label(4 "Camp Positivity Rate") label(6 "Camp All Forms Yield") label(8 "Camp All Forms Rate")) 
graph save validated_per_protocol_outcomes.gph, replace
graph export validated_per_protocol_outcomes.png,replace



**SUBGROUP ANALYSES**

*Subgroup analysis by District MTB yields for intention to treat
menbreg mtb intention_to_treat i.month_date if mtb_district_level==0 || district2:, irr
menbreg mtb intention_to_treat i.month_date if mtb_district_level==0 , offset (log_xrays)|| district2:, irr

menbreg mtb intention_to_treat i.month_date if mtb_district_level==1 || district2:, irr
menbreg mtb intention_to_treat i.month_date if mtb_district_level==1 , offset (log_xrays)|| district2:, irr

menbreg mtb intention_to_treat i.month_date if mtb_district_level==2 || district2:, irr
menbreg mtb intention_to_treat i.month_date if mtb_district_level==2 , offset (log_xrays)|| district2:, irr


*Subgroup analysis by District MTB yields for validated per protocol
menbreg mtb validated_per_protocol i.month_date if mtb_district_level==0 || district2:, irr
estimates store camp_yield_low_district

menbreg mtb validated_per_protocol i.month_date if mtb_district_level==0 , offset (log_xrays)|| district2:, irr
estimates store camp_rate_low_disrict

menbreg mtb validated_per_protocol i.month_date if mtb_district_level==1 || district2:, irr
estimates store camp_yield_medium_district

menbreg mtb validated_per_protocol i.month_date if mtb_district_level==1 , offset (log_xrays)|| district2:, irr
estimates store camp_rate_medium_district

menbreg mtb validated_per_protocol i.month_date if mtb_district_level==2 || district2:, irr
estimates store camp_yield_high_district

menbreg mtb validated_per_protocol i.month_date if mtb_district_level==2 , offset (log_xrays)|| district2:, irr
estimates store camp_rate_high_district

coefplot camp_yield_low_district camp_rate_low_disrict camp_yield_medium_district camp_rate_medium_district camp_yield_high_district camp_rate_high_district, keep (validated_per_protocol) eform (validated_per_protocol) title ("Validated Per Protocol Sub-Group Analysis") xline(1, lcolor (gs10) lpattern(dash)) ylabel ("") xtitle ("Incidence Rate Ratios") xlabel(0 0.5 1 1.5 2) mlabel format(%3.2f) mlabposition(12) mlabgap(*2)
graph save sub_group_analysis_districts.gph, replace
graph export sub_group_analysis_districts.png,replace


*Subgroup analysis by Province MTB yields for validated per protocol
menbreg mtb validated_per_protocol i.month_date if province2==0 || district2:, irr
estimates store camp_yield_punjab

menbreg mtb validated_per_protocol i.month_date if province2==0 , offset (log_xrays)|| district2:, irr
estimates store camp_rate_punjab

*why does this not converge for Baluchistan. Works with poission instead
mepoisson mtb validated_per_protocol i.month_date if province2==1 || district2:, irr
estimates store camp_yield_baluchsitan

mepoisson mtb validated_per_protocol i.month_date if province2==1 , offset (log_xrays)|| district2:, irr
estimates store camp_rate_baluchistan

menbreg mtb validated_per_protocol i.month_date if province2==2 || district2:, irr
estimates store camp_yield_kpk

menbreg mtb validated_per_protocol i.month_date if province2==2 , offset (log_xrays)|| district2:, irr
estimates store camp_rate_kpk

menbreg mtb validated_per_protocol i.month_date if province2==3 || district2:, irr
estimates store camp_yield_sindh

menbreg mtb validated_per_protocol i.month_date if province2==3 , offset (log_xrays)|| district2:, irr
estimates store camp_rate_sindh

coefplot camp_yield_punjab camp_rate_punjab camp_yield_baluchsitan camp_rate_baluchistan camp_yield_kpk camp_rate_kpk camp_yield_sindh camp_rate_sindh, keep (validated_per_protocol) eform (validated_per_protocol) title ("Validated Per Protocol Sub-Group Analysis") xline(1, lcolor (gs10) lpattern(dash)) ylabel ("") xtitle ("Incidence Rate Ratios") xlabel(0 0.5 1 1.5 2) mlabel format(%3.2f) mlabposition(12) mlabgap(*2)
graph save sub_group_analysis_provinces.gph, replace
graph export sub_group_analysis_provinces.png,replace



***********************************************************************************************************************************************************************************************
*Excluding data from October 2025 onwards--05 vans that were added are being dropped
***********************************************************************************************************************************************************************************************


label list van

drop if van ==6
drop if van ==7
drop if van ==8
drop if van ==26
drop if van ==27


*Exclduing from Oct 2025 onwards 
tab intention_to_treat if date_month <23621

tab per_protocol if date_month <23621

*Exclduing from Nov 2024 onwards we have 613 in intervention
tab validated_per_protocol if date_month <23621


**Summary of care cascade--Overall, Control & Intervention Groups Phase 1 only


total NumofPeopleattendedcamp TotalXrays TotalPresumptive   TotalXpertTestDone mtb af_tb ep_tb rr_tb if date_month <23621
total CAD4TB_Abnorma if date_month <23621

total NumofPeopleattendedcamp TotalXrays TotalPresumptive   TotalXpertTestDone mtb af_tb ep_tb rr_tb if date_month <23621 & intention_to_treat==1
total CAD4TB_Abnormal if date_month <23621 & intention_to_treat==1

total NumofPeopleattendedcamp TotalXrays TotalPresumptive   TotalXpertTestDone mtb af_tb ep_tb rr_tb if date_month <23621 & intention_to_treat==0
total CAD4TB_Abnormal if date_month <23621 & intention_to_treat==0

total NumofPeopleattendedcamp TotalXrays TotalPresumptive   TotalXpertTestDone mtb af_tb ep_tb rr_tb if date_month <23621 & per_protocol==1
total CAD4TB_Abnormal if date_month <23621 & per_protocol==1

total NumofPeopleattendedcamp TotalXrays TotalPresumptive   TotalXpertTestDone mtb af_tb ep_tb rr_tb if date_month <23621 & validated_per_protocol==1
total CAD4TB_Abnormal if date_month <23621 & validated_per_protocol==1



*Histograms of overall camps data**
hist mtb if date_month <23621, frequency discrete graphregion(color(white)) bgcolor(white) ytitle ("Number of Camps") xtitle ("Bacteriologically Confrimed TB") lcolor (gs6) fcolor (gs10) 
graph save histogram_mtb_overall.gph, replace
graph export histogram_mtb_overall.png, replace


*AF -TB Histogram restricted at 15 max
hist af_tb if date_month <23621 & af_tb <15, frequency discrete graphregion(color(white)) bgcolor(white) ytitle ("Number of Camps") xtitle (" All-Forms TB") lcolor (gs6) fcolor (gs10) 
graph save histogram_af_tb_overall.gph, replace
graph export histogram_af_tb_overall.png, replace


*Box plots of screening by Control & Intervention
graph box TotalXrays if date_month <23621, over ( intention_to_treat) 
graph save box_plot_xrays_itt.gph, replace
graph export box_plot_xrays_itt.png, replace

graph box TotalXrays if date_month <23621, over ( validated_per_protocol)
graph save box_plot_xrays_validated_pp.gph, replace
graph export box_plot_xrays_validated_pp.png, replace




graph box NumofPeopleattendedcamp if date_month <23621, over ( intention_to_treat)
graph save visitors_itt.gph, replace
graph export visitors_itt.png, replace

graph box NumofPeopleattendedcamp if date_month <23621, over ( validated_per_protocol)
graph save visitors_validated_pp.gph, replace
graph export visitors_validated_pp.png, replace


**Summary by Control vs Intervention for Table 1
sum NumofPeopleattendedcamp if date_month <23621 & intention_to_treat==0, detail
sum TotalXrays if date_month <23621 & intention_to_treat==0, detail
sum CAD4TB_Abnormal if date_month <23621 & intention_to_treat==0, detail
sum TotalPresumptive  if date_month <23621 & intention_to_treat==0, detail
sum TotalXpertTestDone  if date_month <23621 & intention_to_treat==0, detail
sum mtb  if date_month <23621 & intention_to_treat==0, detail
sum af_tb  if date_month <23621 & intention_to_treat==0, detail
sum ep_tb  if date_month <23621 & intention_to_treat==0, detail
sum rr_tb  if date_month <23621 & intention_to_treat==0, detail



sum NumofPeopleattendedcamp if date_month <23621 & intention_to_treat==1, detail
sum TotalXrays if date_month <23621 & intention_to_treat==1, detail
sum CAD4TB_Abnormal if date_month <23621 & intention_to_treat==1, detail
sum TotalPresumptive  if date_month <23621 & intention_to_treat==1, detail
sum TotalXpertTestDone  if date_month <23621 & intention_to_treat==1, detail
sum mtb  if date_month <23621 & intention_to_treat==1, detail
sum af_tb  if date_month <23621 & intention_to_treat==1, detail
sum ep_tb  if date_month <23621 & intention_to_treat==1, detail
sum rr_tb  if date_month <23621 & intention_to_treat==1, detail


*T-Tests comparisons for Cascade by Control & Intervention for Table 1

ttest NumofPeopleattendedcamp if date_month <23621, by( intention_to_treat)
ttest TotalXrays if date_month <23621 , by( intention_to_treat)
ttest CAD4TB_Abnormal if date_month <23621, by( intention_to_treat)
ttest CAD4TB_Normal if date_month <23621, by( intention_to_treat)
ttest TotalPresumptive if date_month <23621, by( intention_to_treat)
ttest TotalXpertTestDone if date_month <23621, by( intention_to_treat)

ttest mtb, by( intention_to_treat)
ttest af_tb, by( intention_to_treat)
ttest ep_tb, by( intention_to_treat)
ttest rr_tb, by( intention_to_treat)

ttest NumofPeopleattendedcamp if date_month <23621, by (validated_per_protocol)
ttest TotalXrays if date_month <23621, by (validated_per_protocol)
ttest CAD4TB_Abnormal if date_month <23621, by (validated_per_protocol)
ttest CAD4TB_Normal if date_month <23621, by (validated_per_protocol)
ttest TotalPresumptive if date_month <23621, by (validated_per_protocol)
ttest TotalXpertTestDone if date_month <23621, by (validated_per_protocol)



tab  intention_to_treat province2 if date_month <23621, row
tab  validated_per_protocol province2 if date_month <23621, row


*Bar charts comapring means of outcomes + Rif Resistant & EP

graph bar mtb if date_month <23621, over (intention_to_treat) title ("Mean MTB - Intentention to Treat")
graph save mean_mtb_phase1_itt.gph, replace
graph export mean_mtb_phase1_itt.png,replace

graph bar af_tb if date_month <23621, over (intention_to_treat) title ("Mean All Forms TB - Intentention to Treat")
graph save mean_af_tb_phase1_itt.gph, replace
graph export mean_af_tb_phase1_itt.png,replace

graph bar mtb if date_month <23621, over (validated_per_protocol) title ("Mean MTB - Validated Per Protocol")
graph save mean_mtb_phase1_validated_pp.gph, replace
graph export mean_mtb_phase1_validated_pp.png,replace

graph bar af_tb if date_month <23621, over (validated_per_protocol) title ("Mean All-Forms TB - Validated Per Protocol")
graph save mean_af_tb_phase1_validated_pp.gph, replace
graph export mean_af_tb_phase1_validated_pp.png,replace


graph bar rr_tb if date_month <23621, over (intention_to_treat) title ("Mean Rif Resistant TB - Intentention to Treat")
graph save mean_rr_tb_phase1_itt.gph, replace
graph export mean_rr_tb_phase1_itt.png,replace

graph bar ep_tb if date_month <23621, over (intention_to_treat) title ("Mean EP-TB - Intentention to Treat")
graph save mean_ep_tb_phase1_itt.gph, replace
graph export mean_ep_tb_phase1_itt.png,replace

graph bar rr_tb if date_month <23621, over (validated_per_protocol) title ("Mean Rif Resistant TB - Validated Per Protocol")
graph save mean_rr_tb_phase1_validated_pp.gph, replace
graph export mean_rr_tb_phase1_validated_pp.png,replace

graph bar ep_tb if date_month <23621, over (intention_to_treat) title ("Mean EP-TB - Validated Per Protocol")
graph save mean_ep_tb_phase1_validated_pp.gph, replace
graph export mean_ep_tb_phase1_validated_pp.png,replace



**Unadjusted Inetion to Treat Analyses without extended duration*****


nbreg mtb intention_to_treat if date_month <23621, irr

nbreg mtb intention_to_treat if date_month <23621, offset (log_xrays) irr

poisson af_tb intention_to_treat if date_month <23621, irr

poisson af_tb intention_to_treat if date_month <23621, offset (log_xrays) irr



**Unadjusted Validated Per Protcol without extended duration*****
nbreg mtb validated_per_protocol if date_month <23621, irr
 
nbreg mtb validated_per_protocol if date_month <23621, offset (log_xrays) irr

poisson af_tb validated_per_protocol if date_month <23621, irr

poisson af_tb validated_per_protocol if date_month <23621, offset (log_xrays) irr



*Intention to Treat without extended duration

menbreg mtb intention_to_treat i.month_date if date_month <23621|| van:, irr
estimates store camp_positivity_yield

menbreg mtb intention_to_treat i.month_date if date_month <23621, offset (log_xrays)|| van:, irr
estimates store camp_positivity_rate

mepoisson af_tb intention_to_treat i.month_date if date_month <23621|| van:, irr
estimates store camp_all_forms_yield

mepoisson af_tb intention_to_treat i.month_date if date_month <23621, offset (log_xrays)|| van:, irr
estimates store camp_all_forms_rate


coefplot camp_positivity_yield camp_positivity_rate camp_all_forms_yield camp_all_forms_rate, keep (intention_to_treat) eform (intention_to_treat) title ("Intention to Treat Analysis") xline(1, lcolor (gs10) lpattern(dash)) ylabel ("") xtitle ("Incidence Rate Ratios") xlabel(0 0.5 1 1.5 2) mlabel format(%3.2f) msymbol(diamond) mlabposition(12) mlabgap(*2) legend(label(2 "Camp Positivity Yield") label(4 "Camp Positivity Rate") label(6 "Camp All Forms Yield") label(8 "Camp All Forms Rate")) ciopts(recast(rcap)   ) 
graph save intention_to_treat_outcomes_phase1.gph, replace
graph export intention_to_treat_outcomes_phase1.png,replace


*Validated Per Protcol without extended duration
menbreg mtb validated_per_protocol i.month_date if date_month <23621|| van:, irr
estimates store camp_positivity_yield

menbreg mtb validated_per_protocol i.month_date if date_month <23621, offset (log_xrays)|| van:, irr
estimates store camp_positivity_rate

mepoisson af_tb validated_per_protocol i.month_date if date_month <23621|| van:, irr
estimates store camp_all_forms_yield

mepoisson af_tb validated_per_protocol i.month_date if date_month <23621, offset (log_xrays)|| van:, irr
estimates store camp_all_forms_rate

coefplot camp_positivity_yield camp_positivity_rate camp_all_forms_yield camp_all_forms_rate, keep (validated_per_protocol) eform (validated_per_protocol) title ("Validated Per Protocol Analysis") xline(1, lcolor (gs10) lpattern(dash)) ylabel ("") xtitle ("Incidence Rate Ratios") xlabel(0 0.5 1 1.5 2) msymbol(diamond) mlabel format(%3.2f) mlabposition(12) mlabgap(*2) legend(label(2 "Camp Positivity Yield") label(4 "Camp Positivity Rate") label(6 "Camp All Forms Yield") label(8 "Camp All Forms Rate")) ciopts(recast(rcap) ) 
graph save validated_per_protocol_outcomes_phase1.gph, replace
graph export validated_per_protocol_outcomes_phase1.png,replace



****************************************************************************************************
****************************************************************************************************
*SUBGROUP WITHOUT EXTENSION AND WTIH VAN AS RANDOM EFFECT
****************************************************************************************************


*Subgroup analysis by Province MTB yields for intentiont to treat
menbreg mtb intention_to_treat i.month_date if province2==0 & date_month <23621|| van:, irr
estimates store camp_yield_punjab_itt

*why does this not converge for Baluchistan. Works with poission instead
mepoisson mtb intention_to_treat i.month_date if province2==1 & date_month <23621|| van:, irr
estimates store camp_yield_baluchsitan_itt

menbreg mtb intention_to_treat i.month_date if province2==2 & date_month <23621|| van:, irr
estimates store camp_yield_kpk_itt

menbreg mtb intention_to_treat i.month_date if province2==3 & date_month <23621|| van:, irr
estimates store camp_yield_sindh_itt

coefplot camp_yield_punjab_itt camp_yield_sindh_itt camp_yield_kpk_itt  camp_yield_baluchsitan_itt, keep (intention_to_treat) eform (intention_to_treat) title ("Intention to Treat Analysis of Camp Yields by Province", size (medium)) xline(1, lcolor (gs10) lpattern(dash)) ylabel ("") xtitle ("Incidence Rate Ratios") xlabel(0 0.5 1 1.5 2 3 4) mlabel format(%3.2f) mlabposition(12) mlabgap(*2) msymbol(diamond) ciopts(recast(rcap) ) legend(label(2 "Punjab") label(4 "Sindh") label(6 "KPK") label(8 "Baluchistan") size(small) )
graph save sub_group_analysis_provinces_phase1_itt.gph, replace
graph export sub_group_analysis_provinces_phase1_itt.png,replace


*Subgroup analysis by Province MTB yields for validated per protocol
menbreg mtb validated_per_protocol i.month_date if province2==0 & date_month <23621|| van:, irr
estimates store camp_yield_punjab

menbreg mtb validated_per_protocol i.month_date if province2==0 & date_month <23621, offset (log_xrays)|| van:, irr
estimates store camp_rate_punjab

*why does this not converge for Baluchistan. Works with poission instead
mepoisson mtb validated_per_protocol i.month_date if province2==1 & date_month <23621|| van:, irr
estimates store camp_yield_baluchsitan

mepoisson mtb validated_per_protocol i.month_date if province2==1 & date_month <23621, offset (log_xrays)|| van:, irr
estimates store camp_rate_baluchistan

menbreg mtb validated_per_protocol i.month_date if province2==2 & date_month <23621|| van:, irr
estimates store camp_yield_kpk

menbreg mtb validated_per_protocol i.month_date if province2==2 & date_month <23621, offset (log_xrays)|| van:, irr
estimates store camp_rate_kpk

menbreg mtb validated_per_protocol i.month_date if province2==3 & date_month <23621|| van:, irr
estimates store camp_yield_sindh

menbreg mtb validated_per_protocol i.month_date if province2==3 & date_month <23621, offset (log_xrays)|| van:, irr
estimates store camp_rate_sindh

coefplot camp_yield_punjab camp_yield_sindh camp_yield_kpk  camp_yield_baluchsitan, keep (validated_per_protocol) eform (validated_per_protocol) title ("Per Protocol Analysis of Camp Yields by Province", size (medium)) xline(1, lcolor (gs10) lpattern(dash)) ylabel ("") xtitle ("Incidence Rate Ratios") xlabel(0 0.5 1 1.5 2 3 4) mlabel format(%3.2f) mlabposition(12) mlabgap(*2) msymbol(diamond) ciopts(recast(rcap) ) legend(label(2 "Punjab") label(4 "Sindh") label(6 "KPK") label(8 "Baluchistan") size(small) )
graph save sub_group_analysis_provinces_phase1.gph, replace
graph export sub_group_analysis_provinces_phase1.png,replace




*Subgroup analysis by District MTB yields for intention to treat
menbreg mtb intention_to_treat i.month_date if mtb_district_level==0 & date_month <23621 || van:, irr
menbreg mtb intention_to_treat i.month_date if mtb_district_level==0 & date_month <23621, offset (log_xrays)|| van:, irr

menbreg mtb intention_to_treat i.month_date if mtb_district_level==1 & date_month <23621|| van:, irr
menbreg mtb intention_to_treat i.month_date if mtb_district_level==1 & date_month <23621, offset (log_xrays)|| van:, irr

menbreg mtb intention_to_treat i.month_date if mtb_district_level==2 & date_month <23621|| van:, irr
menbreg mtb intention_to_treat i.month_date if mtb_district_level==2 & date_month <23621, offset (log_xrays)|| van:, irr


*Subgroup analysis by District MTB yields for validated per protocol
menbreg mtb validated_per_protocol i.month_date if mtb_district_level==0 & date_month <23621|| van:, irr
estimates store camp_yield_low_district

menbreg mtb validated_per_protocol i.month_date if mtb_district_level==0 & date_month <23621, offset (log_xrays)|| van:, irr
estimates store camp_rate_low_disrict

menbreg mtb validated_per_protocol i.month_date if mtb_district_level==1 & date_month <23621|| van:, irr
estimates store camp_yield_medium_district

menbreg mtb validated_per_protocol i.month_date if mtb_district_level==1 & date_month <23621, offset (log_xrays)|| van:, irr
estimates store camp_rate_medium_district

menbreg mtb validated_per_protocol i.month_date if mtb_district_level==2 & date_month <23621|| van:, irr
estimates store camp_yield_high_district

menbreg mtb validated_per_protocol i.month_date if mtb_district_level==2 & date_month <23621, offset (log_xrays)|| van:, irr
estimates store camp_rate_high_district

coefplot camp_yield_low_district camp_rate_low_disrict camp_yield_medium_district camp_rate_medium_district camp_yield_high_district camp_rate_high_district, keep (validated_per_protocol) eform (validated_per_protocol) title ("Validated Per Protocol Sub-Group Analysis - Orginal Randomization", size (medium) ) xline(1, lcolor (gs10) lpattern(dash)) ylabel ("") xtitle ("Incidence Rate Ratios") xlabel(0 0.5 1 1.5 2) mlabel format(%3.2f) mlabposition(12) mlabgap(*2)
graph save sub_group_analysis_districts.gph, replace
graph export sub_group_analysis_districts.png,replace




**Making district subgroups based on data from ACF analysis. 

gen district_prev = 	901	if district2==	1
replace district_prev=	901	if district2==	2
replace district_prev=	1851	if district2==	3
replace district_prev=	901	if district2==	4
replace district_prev=	1328	if district2==	5
replace district_prev=	63	if district2==	6
replace district_prev=	901	if district2==	7
replace district_prev=	607	if district2==	8
replace district_prev=	901	if district2==	9
replace district_prev=	597	if district2==	10
replace district_prev=	1494	if district2==	11
replace district_prev=	1671	if district2==	12
replace district_prev=	631	if district2==	13
replace district_prev=	2344	if district2==	14
replace district_prev=	604	if district2==	15
replace district_prev=	194	if district2==	16
replace district_prev=	1530	if district2==	17
replace district_prev=	1151	if district2==	18
replace district_prev=	469	if district2==	19
replace district_prev=	901	if district2==	20
replace district_prev=	564	if district2==	21
replace district_prev=	901	if district2==	22
replace district_prev=	1867	if district2==	23
replace district_prev=	901	if district2==	24
replace district_prev=	191	if district2==	25
replace district_prev=	191	if district2==	26
replace district_prev=	191	if district2==	27
replace district_prev=	191	if district2==	28
replace district_prev=	191	if district2==	29
replace district_prev=	191	if district2==	30
replace district_prev=	191	if district2==	31
replace district_prev=	1238	if district2==	32
replace district_prev=	3785	if district2==	33
replace district_prev=	901	if district2==	34
replace district_prev=	585	if district2==	35
replace district_prev=	1727	if district2==	36
replace district_prev=	1038	if district2==	37
replace district_prev=	901	if district2==	38
replace district_prev=	290	if district2==	39
replace district_prev=	615	if district2==	40
replace district_prev=	920	if district2==	41
replace district_prev=	2232	if district2==	42
replace district_prev=	876	if district2==	43
replace district_prev=	166	if district2==	44
replace district_prev=	1285	if district2==	45
replace district_prev=	388	if district2==	46
replace district_prev=	923	if district2==	47
replace district_prev=	1942	if district2==	48
replace district_prev=	2928	if district2==	49
replace district_prev=	1752	if district2==	50
replace district_prev=	901	if district2==	51
replace district_prev=	901	if district2==	52
replace district_prev=	515	if district2==	53
replace district_prev=	2956	if district2==	54
replace district_prev=	1370	if district2==	55
replace district_prev=	183	if district2==	56
replace district_prev=	1432	if district2==	57
replace district_prev=	901	if district2==	58
replace district_prev=	248	if district2==	59
replace district_prev=	776	if district2==	60
replace district_prev=	980	if district2==	61
replace district_prev=	860	if district2==	62
replace district_prev=	2551	if district2==	63
replace district_prev=	1250	if district2==	64
replace district_prev=	169	if district2==	65
replace district_prev=	627	if district2==	66
replace district_prev=	4059	if district2==	67
replace district_prev=	307	if district2==	68
replace district_prev=	444	if district2==	69
replace district_prev=	4244	if district2==	70
replace district_prev=	157	if district2==	71
replace district_prev=	939	if district2==	72
replace district_prev=	317	if district2==	73
replace district_prev=	901	if district2==	74
replace district_prev=	901	if district2==	75
replace district_prev=	221	if district2==	76
replace district_prev=	1517	if district2==	77
replace district_prev=	2243	if district2==	78
replace district_prev=	458	if district2==	79
replace district_prev=	458	if district2==	80
replace district_prev=	1688	if district2==	81



*Making Three Categories for Historical Prevalence**
gen district_rate = 0 if district_prev <500
replace district_rate = 0 if district_prev ==500
replace district_rate = 1 if district_prev >500
replace district_rate = 1 if district_prev ==1000
replace district_rate = 2 if district_prev >1000
tab district_rate

********************************************************************************************************************
**Main subgrop Analysis -- Intention to Treat**
********************************************************************************************************************
**Unadjusted ITT
nbreg mtb intention_to_treat if district_rate==0 & date_month <23621, irr

nbreg mtb intention_to_treat if district_rate==1 & date_month <23621, irr

nbreg mtb intention_to_treat if district_rate==2 & date_month <23621, irr

* Unadjsuted validated Per Protocol 

nbreg mtb validated_per_protocol if district_rate==0 & date_month <23621, irr

nbreg mtb validated_per_protocol if district_rate==1 & date_month <23621, irr

nbreg mtb validated_per_protocol if district_rate==2 & date_month <23621, irr


*Adjusted
menbreg mtb intention_to_treat i.month_date if district_rate==0 & date_month <23621|| van:, irr
estimates store district_prev_low_itt

menbreg mtb intention_to_treat i.month_date if district_rate==1 & date_month <23621|| van:, irr
estimates store district_prev_medium_itt

menbreg mtb intention_to_treat i.month_date if district_rate==2 & date_month <23621|| van:, irr
estimates store district_prev_high_itt

coefplot district_prev_low_itt district_prev_medium_itt district_prev_high_itt, keep (intention_to_treat) eform (intention_to_treat) title ("Intention to Treat Analysis by Historical District TB ACF Yields", size (medium)) xline(1, lcolor (gs10) lpattern(dash)) ylabel ("") xtitle ("Incidence Rate Ratios") xlabel(0 0.5 1 1.5 2) msymbol(diamond) mlabel format(%3.2f) mlabposition(12) mlabgap(*2) legend(label(2 "Low-Yield Districts (<0.5%)") label(4 "Medium Yield Districts (0.5-1%)") label(6 "High-yield Districts (>1%)") size(small) ) ciopts(recast(rcap) ) 
graph save sub_group_analysis_historical_districts_itt.gph, replace
graph export sub_group_analysis_historical_districts_itt.png, replace



**Main subgrop Analysis -- Validated Per Protocol**
menbreg mtb validated_per_protocol i.month_date if district_rate==0 & date_month <23621|| van:, irr
estimates store district_prev_low_yield

menbreg mtb validated_per_protocol i.month_date if district_rate==1 & date_month <23621|| van:, irr
estimates store district_prev_medium_yield

menbreg mtb validated_per_protocol i.month_date if district_rate==2 & date_month <23621|| van:, irr
estimates store district_prev_high_yield

coefplot district_prev_low_yield district_prev_medium_yield district_prev_high_yield, keep (validated_per_protocol) eform (validated_per_protocol) title ("Per Protocol Analysis by Historical District TB ACF Yields", size (medium)) xline(1, lcolor (gs10) lpattern(dash)) ylabel ("") xtitle ("Incidence Rate Ratios") xlabel(0 0.5 1 1.5 2) msymbol(diamond) mlabel format(%3.2f) mlabposition(12) mlabgap(*2) legend(label(2 "Low-Yield Districts (<0.5%)") label(4 "Medium Yield Districts (0.5-1%)") label(6 "High-yield Districts (>1%)") size(small) ) ciopts(recast(rcap) ) 
graph save sub_group_analysis_historical_districts.gph, replace
graph export sub_group_analysis_historical_districts.png, replace



**Subgroup analysis by Urban / Rural


gen population_density=	316.7	if district2==	1
replace population_density=	284.6	if district2==	2
replace population_density=	399.6	if district2==	3
replace population_density=	172.3	if district2==	4
replace population_density=	688.6	if district2==	5
replace population_density=	425.9	if district2==	6
replace population_density=	240.5	if district2==	7
replace population_density=	6	if district2==	8
replace population_density=	266.2	if district2==	9
replace population_density=	1843.1	if district2==	10
replace population_density=	591.3	if district2==	11
replace population_density=	221.8	if district2==	12
replace population_density=	1551.7	if district2==	13
replace population_density=	291.3	if district2==	14
replace population_density=	2045.4	if district2==	15
replace population_density=	1007	if district2==	16
replace population_density=	557	if district2==	17
replace population_density=	482.3	if district2==	18
replace population_density=	2448.7	if district2==	19
replace population_density=	434	if district2==	20
replace population_density=	361.1	if district2==	21
replace population_density=	99.7	if district2==	22
replace population_density=	497.6	if district2==	23
replace population_density=	385.7	if district2==	24
replace population_density=	55838.8	if district2==	25
replace population_density=	28220.1	if district2==	26
replace population_density=	3699.8	if district2==	27
replace population_density=	28968.8	if district2==	28
replace population_density=	1126.8	if district2==	29
replace population_density=	19104.6	if district2==	30
replace population_density=	7238.1	if district2==	31
replace population_density=	163.3	if district2==	32
replace population_density=	774.3	if district2==	33
replace population_density=	230.8	if district2==	34
replace population_density=	28.2	if district2==	35
replace population_density=	55.7	if district2==	36
replace population_density=	412.9	if district2==	37
replace population_density=	693.5	if district2==	38
replace population_density=	915.8	if district2==	39
replace population_density=	44.9	if district2==	40
replace population_density=	334.5	if district2==	41
replace population_density=	693.5	if district2==	42
replace population_density=	72	if district2==	43
replace population_density=	1042.4	if district2==	44
replace population_density=	683.1	if district2==	45
replace population_density=	435.6	if district2==	46
replace population_density=	1681.4	if district2==	47
replace population_density=	599	if district2==	48
replace population_density=	574.7	if district2==	49
replace population_density=	1441.1	if district2==	50
replace population_density=	607.5	if district2==	51
replace population_density=	834.3	if district2==	52
replace population_density=	166.1	if district2==	53
replace population_density=	603.2	if district2==	54
replace population_density=	35.9	if district2==	55
replace population_density=	995.8	if district2==	56
replace population_density=	802.2	if district2==	57
replace population_density=	785.3	if district2==	58
replace population_density=	3135.6	if district2==	59
replace population_density=	134.6	if district2==	60
replace population_density=	276.4	if district2==	61
replace population_density=	754.3	if district2==	62
replace population_density=	468.2	if district2==	63
replace population_density=	193.3	if district2==	64
replace population_density=	1868.79	if district2==	65
replace population_density=	900.6	if district2==	66
replace population_density=	215	if district2==	67
replace population_density=	740.1	if district2==	68
replace population_density=	409.5	if district2==	69
replace population_density=	552.1	if district2==	70
replace population_density=	1492.5	if district2==	71
replace population_density=	31.5	if district2==	72
replace population_density=	317.7	if district2==	73
replace population_density=	592.8	if district2==	74
replace population_density=	509.1	if district2==	75
replace population_density=	90.6	if district2==	76
replace population_density=	776.2	if district2==	77
replace population_density=	207.2	if district2==	78
replace population_density=	292.9	if district2==	79
replace population_density=	292.9	if district2==	80
replace population_density=	787.7	if district2==	81


gen urban = 2 if population_density >1400
replace urban = 1 if population_density <1400 & population_density >600
replace urban = 0 if population_density <600
tab urban

menbreg mtb validated_per_protocol i.month_date if urban==2 & date_month <23621|| van:, irr
estimates store urban_yield

menbreg mtb validated_per_protocol i.month_date if urban==1 & date_month <23621|| van:, irr
estimates store peri_urban_yield

menbreg mtb validated_per_protocol i.month_date if urban==0 & date_month <23621|| van:, irr
estimates store rural_yield

coefplot  rural_yield  peri_urban_yield urban_yield , keep (validated_per_protocol) eform (validated_per_protocol) title ("Per Protocol Analysis by Population Density", size (medium)) xline(1, lcolor (gs10) lpattern(dash)) ylabel ("") xtitle ("Incidence Rate Ratios") xlabel(0 0.5 1 1.5 2) msymbol(diamond) mlabel format(%3.2f) mlabposition(12) mlabgap(*2) legend(label(2 "Rural Districts") label(4 "Peri-Urban Districts") label(6 "Urban") size(small) ) ciopts(recast(rcap) ) 
graph save urban_yield.gph, replace
graph export urban_yield.png, replace


*********************************************************
**Subgroup analysis graph for paper
*********************************************************


coefplot  rural_yield  peri_urban_yield urban_yield camp_yield_punjab camp_yield_sindh camp_yield_kpk camp_yield_baluchsitan, keep (validated_per_protocol) eform (validated_per_protocol) ylabel ("") xtitle ("Incidence Rate Ratios") xlabel(0 0.5 1 1.5 2 2.5 3, nogrid) lcolor(gs10) msymbol(diamond)  mcolor(black) mlabposition(12) mlabgap(*2) ciopts(recast(rcap) lcolor(black)) xline(1, lcolor (gs10) lpattern(dash)) legend(off) yscale(noline) subtitle("My Subtitle", position(3)) note ("Risk Ratio", position (9))


********************************************************************************
*POST HOC ANALYSIS FOR SECONDARY OUTCOMES
********************************************************************************


**Rif resistant estimate and EP TB Estmate**

menbreg rr_tb validated_per_protocol i.month_date if date_month <23621|| van:, irr
estimates store rr_tb_pp

menbreg ep_tb validated_per_protocol i.month_date if date_month <23621|| van:, irr
estimates store ep_tb_pp

coefplot rr_tb_pp ep_tb_pp, keep (validated_per_protocol) eform (validated_per_protocol) title ("Per Protocol Analysis - Additional Outcomes") xline(1, lcolor (gs10) lpattern(dash)) ylabel ("") xtitle ("Incidence Rate Ratios") xlabel(0 0.5 1 1.5 2 2.5 3 3.5 4) mlabel format(%3.2f) mlabposition(12) mlabgap(*2) ciopts(recast(rcap)) legend(label(2 "Rif-Resistant TB") label(4 "Extra-Pulmonary TB")) msymbol(diamond)
graph save validated_per_protocol_rr_tb_phase1.gph, replace
graph export validated_per_protocol_rr_tb_phase1.png,replace







