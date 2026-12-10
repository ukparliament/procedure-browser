module Sparql::Get::WorkPackage

  # A method to get a work package.
  def get_work_package( work_package_id )
  
    # We get the work_package query.
    request_body = work_package_query( work_package_id )
  
    # We get the SPARQL response as a CSV.
    csv = get_sparql_response_as_csv( request_body )
    
    # If the work packageable thing doesn't exist, the csv will be an empty array.
    # If the array is an empty array ...
    if csv.empty?
      
      # ... we render a 404 ...
      render_404
      
      # ... and return nil.
      return nil
      
    # Otherwise, if the CSV is not an empty array ...
    else
    
      # We take the one and only row from the CSV ...
      csv.take( 1 ).each do |row|
    
        # ... and create a new work package object.
        work_package = WorkPackage.new
        work_package.identifier = row['workPackage']
        work_package.work_packageable_thing_identifer = row['paper']
        work_package.work_packageable_thing_label = row['paperName']
        work_package.made_available_on = row['combinedDate'].to_date if row['combinedDate']
        work_package.laying_body_identifier = row['layingBody']
        work_package.laying_body_label = row['layingBodyName']
        work_package.procedure_identifier = row['procedure']
        work_package.procedure_label = row['procedureName']
        work_package.day_count = row['dayCount']
        work_package.is_clock_frozen = row['clockFrozen']
        work_package.calculation_style_identifier = row['calculationStyle']
        work_package.calculation_style_label = row['calculationStyleName']
        work_package.work_packageable_thing_link = row['workPackagedThingWebLink'] if row['workPackagedThingWebLink']
        
        # Citation properties
        work_package.si_year = row['sIYear']
        work_package.si_prefix = row['sIprefix']
        work_package.si_number = row['sINumber']
        work_package.command_paper_prefix = row['commandPrefix']
        work_package.command_paper_number = row['commandPaperNumber']
        
        # We return the work package object.
        return work_package
      end
    end
  end
end