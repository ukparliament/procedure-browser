class WorkPackageableThing

  attr_accessor :work_package_identifier
  attr_accessor :procedure_identifier
  attr_accessor :procedure_label
  attr_accessor :identifier
  attr_accessor :label
  attr_accessor :uri
  attr_accessor :lead_government_organisation_identifier
  attr_accessor :lead_government_organisation_label
  
  def id
    self.identifier.split( '/' ).last
  end
  
  def procedure_id
    self.procedure_identifier.split( '/' ).last
  end
  
  def work_package_id
    self.work_package_identifier.split( '/' ).last
  end
  
  def lead_government_organisation_id
    self.lead_government_organisation_identifier.split( '/' ).last
  end
  
  def uri_domain
    uri = URI.parse( self.uri )
    uri.host
  end
end
