* GENeSYS-MOD v4.0 [Global Energy System Model]  ~ August 2025
*
* #############################################################
*
* Licensed under the Apache License, Version 2.0 (the "License");
* you may not use this file except in compliance with the License.
* You may obtain a copy of the License at
*
*     http://www.apache.org/licenses/LICENSE-2.0
*
* Unless required by applicable law or agreed to in writing, software
* distributed under the License is distributed on an "AS IS" BASIS,
* WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
* See the License for the specific language governing permissions and
* limitations under the License.
*
* #############################################################

*
* ###### Eventually move to input data file ######
*

TradeCosts(r,'ETS',y,rr)$(not TradeCosts(r,'ETS',y,rr)) = 0.01;
VariableCost(r,t,m,y)$(not VariableCost(r,t,m,y)) = 0.01;

*
* ##############################################################


*
* ####### Default Values #############
*
*needs to be removed, now in data
RETagTechnology(t,y)$(TagTechnologyToSubsets(t,'EmergingTechnologies')) = 1;
*needs to be removed, now in data
RETagFuel('Power',y) = 1;
RETagFuel('Heat_Buildings',y) = 1;
RETagFuel('Heat_Low_Industrial',y) = 1;
RETagFuel('Heat_MediumHigh_Industrial',y) = 1;
RETagFuel('Heat_MediumLow_Industrial',y) = 1;
RETagFuel('Heat_High_Industrial',y) = 1;





TotalAnnualMaxCapacityInvestment(r,t,y) = 999999;
TotalAnnualMinCapacityInvestment(r,t,y) = 0 ;
TotalTechnologyModelPeriodActivityUpperLimit(r,t) = 999999;
TotalTechnologyModelPeriodActivityLowerLimit(r,t) = 0;
TotalTechnologyAnnualActivityUpperLimit(r,t,y)$(TotalTechnologyAnnualActivityUpperLimit(r,t,y) = 0) = 999999;

*** Same thing, only for resource limits
TotalTechnologyModelPeriodActivityUpperLimit(r,t)$(TagTechnologyToSubsets(t,'FossilFuelGeneration') and not sameas('R_Nuclear',t)) = Readin_TotalTechnologyModelPeriodActivityUpperLimit(r,t);

parameter YearlyDifferenceMultiplier(YEAR_FULL);
YearlyDifferenceMultiplier(y) = max(1,YearVal(y+1)-YearVal(y));

scalar hour_steps;
hour_steps = mod(%elmod_nthhour%,24);
scalar start_hour /%elmod_starthour%/;

*marginal costs for better numerical stability
CapitalCost(r,t,y)$(CapitalCost(r,t,y) = 0) = 0.01;


*
* ####### Bounds for non-supply technologies #############
*
TotalAnnualMaxCapacity(r,t,y)$(TagTechnologyToSubsets(t,'Transformation') and not TotalAnnualMaxCapacity(r,t,y)) = 999999;
TotalAnnualMaxCapacity(r,t,y)$(TagTechnologyToSubsets(t,'FossilPower') and not TotalAnnualMaxCapacity(r,t,y)) = 999999;
TotalAnnualMaxCapacity(r,t,y)$(TagTechnologyToSubsets(t,'FossilFuelGeneration') and not TotalAnnualMaxCapacity(r,t,y)) = 999999;
TotalAnnualMaxCapacity(r,t,y)$(TagTechnologyToSubsets(t,'CHP') and not TotalAnnualMaxCapacity(r,t,y)) = 999999;
TotalAnnualMaxCapacity(r,t,y)$(TagTechnologyToSubsets(t,'Transport') and not TotalAnnualMaxCapacity(r,t,y)) = 999999;
TotalAnnualMaxCapacity(r,t,y)$(TagTechnologyToSubsets(t,'ImportTechnology') and not TotalAnnualMaxCapacity(r,t,y)) = 999999;
TotalAnnualMaxCapacity(r,t,y)$(TagTechnologyToSubsets(t,'Biomass') and not TotalAnnualMaxCapacity(r,t,y)) = 999999;
TotalAnnualMaxCapacity(r,'P_Biomass',y) = 999999;
GroupTotalAnnualMaxCapacity(tg,rg,y)$(not GroupTotalAnnualMaxCapacity(tg,rg,y)) = 999999;


*AvailabilityFactor(r,t,y)$(TagTechnologyToSubsets(t,'ImportTechnology')) = 1;
CapacityFactor(r,t,l,y)$(TagTechnologyToSubsets(t,'ImportTechnology')) = 1 ;
OperationalLife(t)$(TagTechnologyToSubsets(t,'ImportTechnology')) = 1 ;
TotalTechnologyModelPeriodActivityUpperLimit(r,t)$(TagTechnologyToSubsets(t,'ImportTechnology')) = 999999;

TotalAnnualMaxCapacity(r,t,y)$(ResidualCapacity(r,t,y) > TotalAnnualMaxCapacity(r,t,y)) = ResidualCapacity(r,t,y);

AnnualSectoralEmissionLimit(e,se,y)$(not AnnualSectoralEmissionLimit(e,se,y)) = 999999;

*** ReserveMargin initialization
ReserveMargin(r,y)$(not ReserveMargin(r,y)) = 0;


*
* ####### Bounds for storage technologies #############
*
StorageLevelTSStart.fx('S_Battery_Li-Ion',y,l,r)$(mod((ord(l)+(start_hour/hour_steps)),(24/hour_steps)) = 0) = 0;
StorageLevelTSStart.fx('S_Battery_Redox',y,l,r)$(mod((ord(l)+(start_hour/hour_steps)),(24/hour_steps)) = 0) = 0;
StorageLevelTSStart.fx('S_HLI_Tank_Large',y,l,r)$(mod((ord(l)+(start_hour/hour_steps)),(24/hour_steps)) = 0) = 0;
StorageLevelTSStart.fx('S_HB_Tank_Small',y,l,r)$(mod((ord(l)+(start_hour/hour_steps)),(24/hour_steps)) = 0) = 0;
StorageLevelTSStart.fx('S_CAES',y,l,r)$(mod((ord(l)+(start_hour/hour_steps)),(48/hour_steps)) = 0) = 0;


** This scales the capital cost of storage according to the number of days in the model.
CapitalCostStorage(r,s,y) = max(round(CapitalCostStorage(r,s,y)/365*8760/%elmod_nthhour%/(24/hour_steps),4),0.01);

*
* ####### Capacity factor for heat technologies #############
*
CapacityFactor(r,t,l,y)$(sum(ll,CapacityFactor(r,t,ll,y) = 0 and TagTechnologyToSubsets(t,'Heat'))) = 1;
CapacityFactor(r,'P_PV_Rooftop_Commercial',l,y) = CapacityFactor(r,'P_PV_Utility_Avg',l,y) ;
CapacityFactor(r,'P_PV_Rooftop_Residential',l,y) = CapacityFactor(r,'P_PV_Utility_Avg',l,y) ;
CapacityFactor(r,'P_CSP',l,y) = CapacityFactor(r,'P_PV_Utility_Tracking',l,y) ;
CapacityFactor(r,'HB_Solar_Thermal',l,y) = CapacityFactor(r,'P_PV_Utility_Avg',l,y) ;
CapacityFactor(r,'HLI_Solar_Thermal',l,y) = CapacityFactor(r,'P_PV_Utility_Avg',l,y) ;
CapacityFactor(r,'HD_Solar_Thermal',l,y) = CapacityFactor(r,'P_PV_Utility_Avg',l,y) ;

*
* ####### No new capacity construction in 2015 #############
*
NewCapacity.fx('%year%',t,r)$(TagTechnologyToSubsets(t,'Transformation')) = 0;
NewCapacity.fx('%year%',t,r)$(TagTechnologyToSubsets(t,'PowerSupply')) = 0;
NewCapacity.fx('%year%',t,r)$(TagTechnologyToSubsets(t,'SectorCoupling')) = 0;
NewCapacity.fx('%year%',t,r)$(TagTechnologyToSubsets(t,'StorageDummies')) = 0;
NewCapacity.fx('%year%',t,r)$(TagTechnologyToSubsets(t,'Transport')) = 0;
NewCapacity.fx('%year%',t,r)$(TagTechnologyToSubsets(t,'CHP')) = 0;

NewCapacity.up('%year%',t,r)$(TagTechnologyToSubsets(t,'Biomass')) = +INF;
NewCapacity.up('%year%','D_Gas_Methane',r) = +INF;
NewCapacity.up('%year%','X_SMR',r) = +INF;


*
* ####### Dispatch and Curtailment #############
*
TagDispatchableTechnology(TECHNOLOGY) = 1;
TagDispatchableTechnology(t)$(TagTechnologyToSubsets(t,'Solar')) = 0;
TagDispatchableTechnology(t)$(TagTechnologyToSubsets(t,'Wind')) = 0;
AvailabilityFactor(REGION,t,y)$(TagTechnologyToSubsets(t,'Solar')) = 1;
TagDispatchableTechnology('P_Hydro_RoR') = 0;


* curtailment cost from the data (Par_CurtailmentCostFactor), 0.1 where it gives none
CurtailmentCostFactor(r,f,y)$(not CurtailmentCostFactor(r,f,y)) = 0.1;

* PeakingSlackAdd (the region-specific addition) comes from the data (Par_PeakingMarginAdd)
$ifthen.bnd_peaking %switch_peaking_capacity% == 1
PeakingSlack(r,y)  = %set_peaking_slack%;
$endif.bnd_peaking

*
* ####### Dummy-Technologies [enable for test purposes, if model runs infeasible] #############
*
DummyTechnology('Infeasibility_H2') = yes;
DummyTechnology('Infeasibility_HLI') = yes;
DummyTechnology('Infeasibility_HMI') = yes;
DummyTechnology('Infeasibility_HHI') = yes;
DummyTechnology('Infeasibility_HRI') = yes;
DummyTechnology('Infeasibility_Power') = yes;
DummyTechnology('Infeasibility_Mob_Passenger') = yes;
DummyTechnology('Infeasibility_Mob_Freight') = yes;
DummyTechnology('Infeasibility_Natural_Gas') = yes;
DummyTechnology('Infeasibility_HD') = yes;
TagTechnologyToSector(DummyTechnology,'Infeasibility') = 1;
AvailabilityFactor(r,DummyTechnology,y) = 0;


*
* ####### infeasibility technologies default values #############
*
$ifthen %switch_infeasibility_tech% == 1
OutputActivityRatio(REGION,'Infeasibility_H2','H2','1',y) = 1;
OutputActivityRatio(REGION,'Infeasibility_HLI','Heat_Low_Industrial','1',y) = 1;
OutputActivityRatio(REGION,'Infeasibility_HMI','Heat_MediumHigh_Industrial','1',y) = 1;
OutputActivityRatio(REGION,'Infeasibility_HMI','Heat_MediumLow_Industrial','1',y) = 1;
OutputActivityRatio(REGION,'Infeasibility_HHI','Heat_High_Industrial','1',y) = 1;
OutputActivityRatio(REGION,'Infeasibility_HRI','Heat_Buildings','1',y) = 1;
OutputActivityRatio(REGION,'Infeasibility_Power','Power','1',y) = 1;
OutputActivityRatio(REGION,'Infeasibility_Mob_Passenger','Mobility_Passenger','1',y) = 1 ;
OutputActivityRatio(REGION,'Infeasibility_Mob_Freight','Mobility_Freight','1',y) = 1 ;
OutputActivityRatio(REGION,'Infeasibility_Natural_Gas','Gas_Natural','1',y) = 1;
OutputActivityRatio(REGION,'Infeasibility_HD','Heat_District','1',y) = 1;

CapacityToActivityUnit(DummyTechnology) = 31.56;
TotalAnnualMaxCapacity(r,DummyTechnology,y) = 999999;
AnnualMaxNewCapacity(r,DummyTechnology,y) = 999999;  

FixedCost(r,DummyTechnology,y) = 999;
CapitalCost(r,DummyTechnology,y) = 999;
VariableCost(r,DummyTechnology,m,y) = 999;
AvailabilityFactor(r,DummyTechnology,y) = 1;
CapacityFactor(r,DummyTechnology,l,y) = 1 ;
OperationalLife(DummyTechnology) = 1 ;
EmissionActivityRatio(r,DummyTechnology,m,e,y) = 0;
$endif


*
* ####### CCS #############
*
$ifthen %switch_ccs% == 1
AvailabilityFactor(r,t,y)$(TagTechnologyToSubsets(t,'CCS')) = 0;
AvailabilityFactor(r,t,y)$(YearVal(y) > 2020 and RegionalCCSLimit(r) and TagTechnologyToSubsets(t,'CCS')) = 0.95;

TotalAnnualMaxCapacity(r,t,y)$(TagTechnologyToSubsets(t,'CCS')) = 99999;
TotalAnnualMaxCapacity(r,t,y)$(AvailabilityFactor(r,t,y) = 0 and TagTechnologyToSubsets(t,'CCS')) = 0;

TotalTechnologyAnnualActivityUpperLimit(r,t,y)$(TagTechnologyToSubsets(t,'CCS')) = 99999;
TotalTechnologyAnnualActivityUpperLimit(r,t,y)$(AvailabilityFactor(r,t,y) = 0 and TagTechnologyToSubsets(t,'CCS')) = 0;

ProductionByTechnologyAnnual.up(y,t,f,r)$(TagTechnologyToSubsets(t,'CCS')) = +INF;
ProductionByTechnologyAnnual.fx(y,t,f,r)$(AvailabilityFactor(r,t,y) = 0 and TagTechnologyToSubsets(t,'CCS')) = 0;

TotalAnnualMaxCapacity(r,'A_Air',y) = 99999;
TotalTechnologyAnnualActivityUpperLimit(r,'A_Air',y) = 99999;

EmissionActivityRatio(r,'X_DAC_HT',m,e,y) = -1;
EmissionActivityRatio(r,'X_DAC_LT',m,e,y) = -1;

$else

AvailabilityFactor(r,t,y)$(TagTechnologyToSubsets(t,'CCS')) = 0;
TotalAnnualMaxCapacity(r,t,y)$(TagTechnologyToSubsets(t,'CCS')) = 0;
ProductionByTechnologyAnnual.fx(y,t,f,r)$(TagTechnologyToSubsets(t,'CCS')) = 0;
$endif



loop(y,
SpecifiedAnnualDemand(r,f,y)$(not sameas(f,'H2') and not sameas(f,'Heat_District') and YearVal(y)>%year%) =
SpecifiedAnnualDemand(r,f,y-1)*(1+SpecifiedDemandDevelopment(r,f,y)*YearlyDifferenceMultiplier(y-1))
);

*
* ####### Limits on the production of a fuel by a technology (from the data) #############
* An absolute maximum and minimum, and a maximum share of the region's demand for the fuel (after the
* demand forecast above). A maximum of 0 arrives as EPS, so the condition holds for it.
*
ProductionByTechnologyAnnual.up(y,t,f,r)$TotalAnnualMaxProduction(r,t,f,y) = TotalAnnualMaxProduction(r,t,f,y);
ProductionByTechnologyAnnual.up(y,t,f,r)$MaxProductionShareOfDemand(r,t,f,y) =
  min(ProductionByTechnologyAnnual.up(y,t,f,r), SpecifiedAnnualDemand(r,f,y)*MaxProductionShareOfDemand(r,t,f,y));
ProductionByTechnologyAnnual.lo(y,t,f,r)$TotalAnnualMinProduction(r,t,f,y) = TotalAnnualMinProduction(r,t,f,y);

*
* ####### Historic capacity lock (switch historic_capacity_lock_year, 0 = off) #############
* In the lock year no new PowerSupply capacity is built, unless the data sets a minimum for the
* technology in the region (AnnualMinNewCapacity, TotalAnnualMinCapacity or a group minimum of a
* subset holding it) or exempts it (CapacityLockExemption).
*
$ifthen.lock not %historic_capacity_lock_year% == 0
NewCapacity.up('%historic_capacity_lock_year%',t,r)$(TagTechnologyToSubsets(t,'PowerSupply')
    and not AnnualMinNewCapacity(r,t,'%historic_capacity_lock_year%')
    and not TotalAnnualMinCapacity(r,t,'%historic_capacity_lock_year%')
    and not sum((tg,rg)$(TagTechnologyToSubsets(t,tg) and TagRegionToSubsets(r,rg)), GroupTotalAnnualMinCapacity(tg,rg,'%historic_capacity_lock_year%'))
    and not CapacityLockExemption(r,t)) = 0;
$endif.lock