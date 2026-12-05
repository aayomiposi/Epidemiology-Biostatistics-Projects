/* Simulated rows with the variable names and formats of "Printer new.sas".
   Profession_1 is coded 1/2/3 and smok is coded 1/2/3/9, as in that file. */
proc format;
  value Profess 1="other officers" 2="service technicians" 3="clerks";
  value smoke 1="Non-smoker" 2="Ex-smoker" 3="Smoker" 9="Unknown";
run;

data finaloutput;
  do i = 1 to 96;
    Profession_1 = 1 + mod(i, 3);
    smok = 1 + mod(i, 4);
    if smok = 4 then smok = 9;
    /* service technicians (2) have the most symptoms, clerks (3) the fewest */
    if Profession_1 = 2 then p = 0.70;
    else if Profession_1 = 1 then p = 0.40;
    else p = 0.15;
    final_resp = (mod(floor(i * 7.31), 100) / 100 < p);
    output;
  end;
  keep Profession_1 smok final_resp;
  format Profession_1 Profess. smok smoke.;
run;

title "As written: Profession_1 and smok are not in CLASS";
proc logistic data=finaloutput descending;
  model final_resp=Profession_1 smok;
run;

title "With CLASS: one odds ratio per profession group and smoking group";
proc logistic data=finaloutput descending;
  class Profession_1 (ref="other officers") smok (ref="Non-smoker");
  model final_resp=Profession_1 smok;
run;
