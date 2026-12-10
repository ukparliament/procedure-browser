# == Schema Information
#
# Table name: work_packages
#
#  id                               :bigint           not null, primary key
#  calculation_style_identifier     :text
#  calculation_style_label          :text
#  has_committee_concerns           :boolean
#  has_motion_tabled                :boolean
#  identifier                       :text
#  made_available_on                :date
#  making_available_identifier      :text
#  procedure_identifier             :text
#  procedure_label                  :text
#  search_vector                    :tsvector
#  work_packageable_thing_identifer :text
#  work_packageable_thing_label     :text
#  created_at                       :datetime         not null
#  updated_at                       :datetime         not null
#
# Indexes
#
#  index_work_packages_on_search_vector  (search_vector) USING gin
#
class WorkPackage < ApplicationRecord
  include PgSearch::Model
  
  attr_accessor :work_packageable_thing_link
  attr_accessor :laying_body_identifier
  attr_accessor :laying_body_label
  attr_accessor :day_count
  attr_accessor :is_clock_frozen
  
  attr_accessor :si_number
  attr_accessor :si_year
  attr_accessor :si_prefix
  attr_accessor :command_paper_prefix
  attr_accessor :command_paper_number
  attr_accessor :treaty_series_citation

  SEARCH_ON = [
                :identifier,
                :work_packageable_thing_identifer,
                :work_packageable_thing_label,
                :making_available_identifier,
                :procedure_identifier,
                :procedure_label,
                :calculation_style_identifier,
                :calculation_style_label
              ]

  multisearchable against: SEARCH_ON
  pg_search_scope :fuzzy_search,
                   against: SEARCH_ON,
                  using: {
                    tsearch: {
                      tsvector_column: "search_vector",
                      prefix: true,
                      dictionary: "english"
                    }
                  }

  def id
    identifier.split( '/' ).last
  end
  
  def procedure_id
    procedure_identifier.split( '/' ).last
  end
  
  def work_packageable_thing_id
    work_packageable_thing_identifer.split( '/' ).last
  end
  
  def calculation_style_id
    calculation_style_identifier.split( '/' ).last
  end
  
  def laying_body_id
    laying_body_identifier.split( '/' ).last
  end
  
  def is_flagged?
    return true if has_committee_concerns? || has_motion_tabled?

    false
  end
  
  def explanatory_memorandum_link
    explanatory_memorandum_url = ''
    
    # If the work package is not subject to the Legislative Reform Order procedure ...
    if self.procedure_id != 'kgFvgMIf'
    
    
      # If the work package has a working packagable thing link ...
      if self.work_packageable_thing_link
    
        # ... we parse the link into a URI.
        uri = URI.parse( self.work_packageable_thing_link )
      
        # We split the path on slashes.
        path_parts = uri.path.split( '/' )
      
        # If this is a legislation.gov.uk URL ...
        if uri.host == 'www.legislation.gov.uk'
      
          # We construct the URL of the explanatory memorandum.
          explanatory_memorandum_url += uri.scheme
          explanatory_memorandum_url += '://'
          explanatory_memorandum_url += uri.host
          explanatory_memorandum_url += '/'
          explanatory_memorandum_url += path_parts[1]
          explanatory_memorandum_url += '/'
          explanatory_memorandum_url += path_parts[2]
          explanatory_memorandum_url += '/'
          explanatory_memorandum_url += path_parts[3]
          explanatory_memorandum_url += '/memorandum'
        end
      end
    end
    explanatory_memorandum_url
  end
end
