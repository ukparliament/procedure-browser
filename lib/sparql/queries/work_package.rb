module Sparql::Queries::WorkPackage

   # A SPARQL query to get a work package.
  def work_package_query( work_package_id )
    [
  
      # The title of the SPARQL query.
      'A work package',
    
      # The link to the SPARQL query.
      'https://api.parliament.uk/s/dac058f9',
    
      # The SPARQL query.
      "
# We declare the Parliament and ID namespaces.
PREFIX : <https://id.parliament.uk/schema/>
PREFIX id: <https://id.parliament.uk/>

# We select the properties we want to appear in results. The asterisk will select all properties from the query.
SELECT DISTINCT ?paper ?paperName ?workPackage ?sIprefix ?sINumber ?sIYear ?commandPrefix ?commandPaperNumber ?combinedDate ?workPackagedThingWebLink ?procedure ?procedureName ?calculationStyle ?calculationStyleName ?clockFrozen ?layingBody ?layingBodyName ?dayCount
WHERE {
  # We specify a particular work package id.
  VALUES ?workPackage { id:#{work_package_id} }

  # We find all papers with a name and a work package.
  ?paper a :WorkPackagedThing ;
         :name ?paperName ;
         :workPackagedThingHasWorkPackage ?workPackage .

  # We specify that a paper might have a web link, prefix, paper number and year.
  OPTIONAL {
    ?paper :workPackagedThingHasWorkPackagedThingWebLink ?workPackagedThingWebLink .
  }
  OPTIONAL {
    ?paper :statutoryInstrumentPaperPrefix ?sIprefix .
  }
  OPTIONAL {
    ?paper :statutoryInstrumentPaperNumber ?sINumber .
  }
  OPTIONAL {
    ?paper :statutoryInstrumentPaperYear ?sIYear .
  }
  OPTIONAL {
    ?paper :treatyCommandPaperNumber ?commandPaperNumber .
  }
  OPTIONAL {
    ?paper :treatyCommandPaperPrefix ?commandPrefix .
  }

  # We find the making available business item, if there is one, of the work packages and it's date.
  OPTIONAL {
    ?workPackage :workPackageHasBusinessItem ?businessItem .
    ?businessItem :businessItemHasProcedureStep ?step ;
                  :businessItemDate ?businessItemDate .

    VALUES ?step { id:isWn7s3K id:cspzmb6w id:ITNO9JWr id:otscOTzB }
  }

  # Some work packages have one or more available business items in one work package, one being earlier than the other.
  # We find the earliest available business item, if there is one, of the work packages and it's date.
  OPTIONAL {
    ?workPackage :workPackageHasBusinessItem ?businessItem2 .
    ?businessItem2 :businessItemHasProcedureStep id:AmYrFxwO ;
                   :businessItemDate ?businessItemDate2 .
  }

  # We look for work packages with a procedure and the procedure's name.
  ?workPackage :workPackageHasProcedure ?procedure .
  ?procedure :name ?procedureName .

  # We specify that a work package may have a calculcation style with it's name but that a calculation style is not required.
  OPTIONAL {
    ?workPackage :workPackageHasCalculationStyle ?calculationStyle .
    ?calculationStyle :name ?calculationStyleName .
  }

  # We show the boolean of whether the work package's clock is frozen.
  ?workPackage :workPackageIsClockFrozen ?clockFrozen .

  # We check to see if the paper has a laying body.
  OPTIONAL {
    ?paper :laidThingHasLaying ?laying .
    ?laying :businessItemHasProcedureStep id:cspzmb6w ;
            :layingHasLayingBody ?layingBody .
    ?layingBody :name ?layingBodyName .
  }

  # We check to see if the work package has a day count.
  # This is only relevant for made affirmative instruments where the day count is set at a work package level rather than a clock level.
  OPTIONAL {
    ?workPackage :workPackageDayCount ?dayCount .
  }

  # We combine the two business item dates into one date for ordering purposes.
  BIND (COALESCE(?businessItemDate, ?businessItemDate2) AS ?combinedDate)
}
      "
    ]
  end
end
