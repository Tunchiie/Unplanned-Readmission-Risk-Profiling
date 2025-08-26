{{ config(materialized='table') }}

with hospital_performance as (
    select * from {{ ref('mart_hospital_performance') }}
),

-- Strategic peer group segmentation for competitive analysis
peer_groups as (
    select
        facility_id,
        facility_name,
        state,
        hospital_type,
        hospital_ownership,
        overall_rating,
        
        -- Volume-based market segmentation with null handling
        case 
            when total_patient_volume is null then 'Unknown Volume'
            when total_patient_volume >= 10000 then 'Large Volume'
            when total_patient_volume >= 5000 then 'Medium Volume'  
            when total_patient_volume >= 1000 then 'Small Volume'
            else 'Very Small Volume'
        end as volume_tier,
        
        -- Regional market classification
        case 
            when state in ('CA', 'TX', 'FL', 'NY', 'PA') then 'Large State'
            when state in ('IL', 'OH', 'GA', 'NC', 'MI', 'NJ', 'VA', 'WA', 'AZ', 'MA') then 'Medium State'
            else 'Small State'
        end as state_tier,
        
        -- Comprehensive peer group taxonomy
        -- Comprehensive peer group taxonomy with null safety
        concat(
            coalesce(hospital_type, 'Unknown Type'), ' - ',
            coalesce(hospital_ownership, 'Unknown Ownership'), ' - ',
            case 
                when total_patient_volume is null then 'Unknown Volume'
                when total_patient_volume >= 5000 then 'High Volume'
                else 'Lower Volume'
            end
        ) as peer_group,
        
        -- Performance metrics for competitive benchmarking
        total_patient_volume,
        patient_return_rate_pct,
        mortality_performance_pct,
        safety_performance_pct,
        readmission_performance_pct,
        avg_readmission_score,
        measures_better_than_national,
        measures_worse_than_national,
        total_readmission_measures
        
    from hospital_performance
),

peer_benchmarks as (
    select
        peer_group,
        
        -- Competitive cohort size and market context
        count(*) as peer_group_size,
        
        -- Patient volume distribution within peer group
        avg(total_patient_volume) as peer_avg_volume,
        percentile_cont(total_patient_volume, 0.5) as peer_median_volume,
        percentile_cont(total_patient_volume, 0.25) as peer_q1_volume,
        percentile_cont(total_patient_volume, 0.75) as peer_q3_volume,
        
        -- Peer group quality performance standards
        avg(overall_rating) as peer_avg_rating,
        avg(mortality_performance_pct) as peer_avg_mortality_pct,
        avg(safety_performance_pct) as peer_avg_safety_pct,
        avg(readmission_performance_pct) as peer_avg_readmission_pct,
        avg(avg_readmission_score) as peer_avg_readmission_score,
        avg(patient_return_rate_pct) as peer_avg_return_rate,
        
        -- Peer group performance quartile distributions
        percentile_cont(overall_rating, 0.25) as peer_q1_rating,
        percentile_cont(overall_rating, 0.5) as peer_median_rating,
        percentile_cont(overall_rating, 0.75) as peer_q3_rating,
        
        percentile_cont(avg_readmission_score, 0.25) as peer_q1_readmission_score,
        percentile_cont(avg_readmission_score, 0.5) as peer_median_readmission_score,
        percentile_cont(avg_readmission_score, 0.75) as peer_q3_readmission_score
        
    from peer_groups
    group by peer_group
),

hospital_comparisons as (
    select
        p.*,
        b.peer_group_size,
        
        -- Competitive volume positioning analysis
        b.peer_avg_volume,
        b.peer_median_volume,
        case 
            when p.total_patient_volume is null or b.peer_avg_volume is null or b.peer_avg_volume = 0 then null
            else round((p.total_patient_volume - b.peer_avg_volume) / b.peer_avg_volume * 100, 1)
        end as volume_vs_peer_pct,
        
        -- Competitive quality performance gap analysis
        b.peer_avg_rating,
        case 
            when p.overall_rating is null or b.peer_avg_rating is null then null
            else round(p.overall_rating - b.peer_avg_rating, 2)
        end as rating_vs_peer_diff,
        
        b.peer_avg_mortality_pct,
        case 
            when p.mortality_performance_pct is null or b.peer_avg_mortality_pct is null then null
            else round(p.mortality_performance_pct - b.peer_avg_mortality_pct, 1)
        end as mortality_vs_peer_diff,
        
        b.peer_avg_safety_pct,
        case 
            when p.safety_performance_pct is null or b.peer_avg_safety_pct is null then null
            else round(p.safety_performance_pct - b.peer_avg_safety_pct, 1)
        end as safety_vs_peer_diff,
        
        b.peer_avg_readmission_pct,
        case 
            when p.readmission_performance_pct is null or b.peer_avg_readmission_pct is null then null
            else round(p.readmission_performance_pct - b.peer_avg_readmission_pct, 1)
        end as readmission_vs_peer_diff,
        
        b.peer_avg_readmission_score,
        case 
            when p.avg_readmission_score is null or b.peer_avg_readmission_score is null then null
            else round(p.avg_readmission_score - b.peer_avg_readmission_score, 2)
        end as readmission_score_vs_peer_diff,
        
        b.peer_avg_return_rate,
        case 
            when p.patient_return_rate_pct is null or b.peer_avg_return_rate is null then null
            else round(p.patient_return_rate_pct - b.peer_avg_return_rate, 1)
        end as return_rate_vs_peer_diff,
        
        -- Competitive ranking within peer cohort
        row_number() over (partition by p.peer_group order by p.overall_rating desc) as peer_rank_by_rating,
        row_number() over (partition by p.peer_group order by p.avg_readmission_score asc) as peer_rank_by_readmission,
        row_number() over (partition by p.peer_group order by p.mortality_performance_pct desc) as peer_rank_by_mortality,
        row_number() over (partition by p.peer_group order by p.safety_performance_pct desc) as peer_rank_by_safety,
        
        -- Peer group performance percentile positioning
        percent_rank() over (partition by p.peer_group order by p.overall_rating) as peer_rating_percentile,
        percent_rank() over (partition by p.peer_group order by p.avg_readmission_score desc) as peer_readmission_percentile,
        percent_rank() over (partition by p.peer_group order by p.mortality_performance_pct) as peer_mortality_percentile,
        percent_rank() over (partition by p.peer_group order by p.safety_performance_pct) as peer_safety_percentile,
        
        -- Strategic performance tier within peer group
        case 
            when percent_rank() over (partition by p.peer_group order by p.overall_rating) >= 0.75 then 'Top Quartile'
            when percent_rank() over (partition by p.peer_group order by p.overall_rating) >= 0.5 then 'Second Quartile'
            when percent_rank() over (partition by p.peer_group order by p.overall_rating) >= 0.25 then 'Third Quartile'
            else 'Bottom Quartile'
        end as peer_performance_quartile,
        
        b.peer_q1_rating,
        b.peer_median_rating,
        b.peer_q3_rating
        
    from peer_groups p
    join peer_benchmarks b on p.peer_group = b.peer_group
),

competitive_analysis as (
    select
        *,
        
        -- Market positioning and competitive advantage assessment
        -- Market positioning with null handling
        case 
            when rating_vs_peer_diff is null then 'Unknown Quality Position'
            when rating_vs_peer_diff >= 1.0 then 'Significant Quality Advantage'
            when rating_vs_peer_diff >= 0.5 then 'Moderate Quality Advantage'
            when rating_vs_peer_diff <= -1.0 then 'Significant Quality Disadvantage'
            when rating_vs_peer_diff <= -0.5 then 'Moderate Quality Disadvantage'
            else 'Comparable Quality'
        end as quality_competitive_position,
        
        case 
            when readmission_score_vs_peer_diff is null then 'Unknown Readmission Position'
            when readmission_score_vs_peer_diff <= -5.0 then 'Significantly Better Readmission Performance'
            when readmission_score_vs_peer_diff <= -2.0 then 'Better Readmission Performance'
            when readmission_score_vs_peer_diff >= 5.0 then 'Significantly Worse Readmission Performance'
            when readmission_score_vs_peer_diff >= 2.0 then 'Worse Readmission Performance'
            else 'Average Readmission Performance'
        end as readmission_competitive_position,
        
        -- Weighted composite competitive performance index
        round(
            (peer_rating_percentile * 0.4 +
             peer_readmission_percentile * 0.3 +
             peer_mortality_percentile * 0.15 +
             peer_safety_percentile * 0.15) * 100,
            1
        ) as composite_competitive_score,
        
        -- Strategic improvement opportunities relative to peers
        array(
            select improvement_area
            from unnest([
                case when mortality_vs_peer_diff < -10 then 'Mortality Performance' end,
                case when safety_vs_peer_diff < -10 then 'Safety Performance' end,
                case when readmission_vs_peer_diff < -10 then 'Readmission Performance' end,
                case when rating_vs_peer_diff < -0.5 then 'Overall Quality Rating' end
            ]) as improvement_area
            where improvement_area is not null
        ) as improvement_opportunities,
        
        -- Competitive differentiators and market strengths
        array(
            select strength_area
            from unnest([
                case when mortality_vs_peer_diff > 10 then 'Mortality Performance' end,
                case when safety_vs_peer_diff > 10 then 'Safety Performance' end,
                case when readmission_vs_peer_diff > 10 then 'Readmission Performance' end,
                case when rating_vs_peer_diff > 0.5 then 'Overall Quality Rating' end
            ]) as strength_area
            where strength_area is not null
        ) as competitive_strengths
        
    from hospital_comparisons
)

select
    -- Hospital profile and market context
    facility_id,
    facility_name,
    state,
    hospital_type,
    hospital_ownership,
    
    -- Competitive peer group segmentation
    peer_group,
    peer_group_size,
    volume_tier,
    state_tier,
    
    -- Current quality and volume performance
    overall_rating,
    avg_readmission_score,
    mortality_performance_pct,
    safety_performance_pct,
    readmission_performance_pct,
    total_patient_volume,
    
    -- Competitive peer group performance standards
    round(peer_avg_rating, 2) as peer_avg_rating,
    round(peer_avg_readmission_score, 2) as peer_avg_readmission_score,
    round(peer_avg_mortality_pct, 1) as peer_avg_mortality_pct,
    round(peer_avg_safety_pct, 1) as peer_avg_safety_pct,
    
    -- Competitive gap analysis vs peer group
    rating_vs_peer_diff,
    readmission_score_vs_peer_diff,
    mortality_vs_peer_diff,
    safety_vs_peer_diff,
    
    -- Peer group competitive positioning
    peer_rank_by_rating,
    peer_rank_by_readmission,
    peer_performance_quartile,
    round(peer_rating_percentile * 100, 1) as peer_rating_percentile_rank,
    round(peer_readmission_percentile * 100, 1) as peer_readmission_percentile_rank,
    
    -- Market positioning and competitive assessment
    quality_competitive_position,
    readmission_competitive_position,
    composite_competitive_score,
    
    -- Executive insights and strategic opportunities
    improvement_opportunities,
    competitive_strengths,
    
    -- Market position classification and strategy
    case 
        when composite_competitive_score >= 80 then 'Market Leader'
        when composite_competitive_score >= 60 then 'Strong Competitor'
        when composite_competitive_score >= 40 then 'Average Performer'
        when composite_competitive_score >= 20 then 'Below Average Performer'
        else 'Needs Significant Improvement'
    end as market_position,
    
    current_timestamp() as updated_at
    
from competitive_analysis
order by composite_competitive_score desc, facility_name