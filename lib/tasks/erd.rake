namespace :erd do
  desc "Generate ERD diagram (requires database connection)"
  task generate: :environment do
    require 'rails_erd/diagram'
    
    begin
      RailsERD::Diagram.create(
        filetype: :pdf,
        filename: 'doc/ERD',
        title: 'Ledgit Database ERD',
        orientation: :horizontal,
        attributes: [:content, :foreign_keys, :timestamps]
      )
      puts "✅ ERD diagram generated successfully at doc/ERD.pdf"
    rescue => e
      puts "❌ Error generating ERD: #{e.message}"
      puts "💡 Make sure PostgreSQL is running and database is set up"
    end
  end
  
  desc "Generate ERD diagram as PNG"
  task png: :environment do
    require 'rails_erd/diagram'
    
    begin
      RailsERD::Diagram.create(
        filetype: :png,
        filename: 'doc/ERD',
        title: 'Ledgit Database ERD',
        orientation: :horizontal,
        attributes: [:content, :foreign_keys, :timestamps]
      )
      puts "✅ ERD diagram generated successfully at doc/ERD.png"
    rescue => e
      puts "❌ Error generating ERD: #{e.message}"
      puts "💡 Make sure PostgreSQL is running and database is set up"
    end
  end
end

