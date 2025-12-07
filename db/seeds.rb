# frozen_string_literal: true

# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "Seeding templates..."

templates = [
  {
    name: "Elegant Classic",
    slug: "elegant-classic",
    description: "Un design intemporel et raffiné avec des polices serif élégantes et une palette de couleurs neutres.",
    category: "elegant",
    is_premium: false,
    default_colors: { primary: "#2C3E50", secondary: "#ECF0F1", accent: "#C9A959" },
    default_fonts: { heading: "Playfair Display", body: "Lato" }
  },
  {
    name: "Bohème Romantique",
    slug: "boheme-romantique",
    description: "Un style bohème avec des tons terreux, des illustrations florales et une ambiance chaleureuse.",
    category: "boheme",
    is_premium: false,
    default_colors: { primary: "#8B4513", secondary: "#FAF0E6", accent: "#DEB887" },
    default_fonts: { heading: "Amatic SC", body: "Quicksand" }
  },
  {
    name: "Moderne Minimaliste",
    slug: "moderne-minimaliste",
    description: "Un design épuré et contemporain avec beaucoup d'espace blanc et des lignes nettes.",
    category: "moderne",
    is_premium: false,
    default_colors: { primary: "#1A1A1A", secondary: "#FFFFFF", accent: "#FF6B6B" },
    default_fonts: { heading: "Montserrat", body: "Open Sans" }
  },
  {
    name: "Champêtre Provence",
    slug: "champetre-provence",
    description: "Inspiré des mariages en plein air avec des touches de lavande et un style rustique chic.",
    category: "champetre",
    is_premium: false,
    default_colors: { primary: "#6B5B95", secondary: "#FFFAF0", accent: "#88B04B" },
    default_fonts: { heading: "Dancing Script", body: "Nunito" }
  },
  {
    name: "Luxe Doré",
    slug: "luxe-dore",
    description: "Un design luxueux avec des accents dorés et une typographie sophistiquée.",
    category: "elegant",
    is_premium: true,
    default_colors: { primary: "#1C1C1C", secondary: "#FAFAFA", accent: "#D4AF37" },
    default_fonts: { heading: "Cormorant Garamond", body: "Josefin Sans" }
  },
  {
    name: "Jardin Secret",
    slug: "jardin-secret",
    description: "Un thème enchanteur inspiré des jardins anglais avec des motifs floraux délicats.",
    category: "boheme",
    is_premium: true,
    default_colors: { primary: "#2E5339", secondary: "#FFF8F0", accent: "#E8B4B8" },
    default_fonts: { heading: "Libre Baskerville", body: "Source Sans Pro" }
  }
]

templates.each do |template_data|
  Template.find_or_create_by!(slug: template_data[:slug]) do |template|
    template.assign_attributes(template_data)
  end
end

puts "Created #{Template.count} templates"

# Development seeds
if Rails.env.development?
  puts "Creating development data..."

  # Create a demo user
  demo_user = User.find_or_create_by!(email: "demo@example.com") do |user|
    user.password = "password123"
    user.password_confirmation = "password123"
    user.name = "Demo User"
    user.role = :couple
  end

  puts "Created demo user: #{demo_user.email}"

  # Create a demo site
  template = Template.first
  demo_site = Site.find_or_create_by!(slug: "marie-jean-2025") do |site|
    site.user = demo_user
    site.template = template
    site.partner1_name = "Marie"
    site.partner2_name = "Jean"
    site.wedding_date = Date.new(2025, 6, 15)
    site.wedding_time = "15:00"
    site.story = "Nous nous sommes rencontrés lors d'une soirée d'amis en 2020..."
    site.message = "Nous sommes ravis de vous convier à notre mariage !"
    site.is_published = true
    site.is_paid = true
  end

  puts "Created demo site: #{demo_site.slug}"

  # Create demo locations
  Location.find_or_create_by!(site: demo_site, name: "Château de Versailles") do |loc|
    loc.location_type = :both
    loc.address = "Place d'Armes"
    loc.city = "Versailles"
    loc.postal_code = "78000"
    loc.country = "France"
  end

  # Create demo events
  Event.find_or_create_by!(site: demo_site, name: "Cérémonie") do |event|
    event.location = Location.first
    event.starts_at = DateTime.new(2025, 6, 15, 15, 0)
    event.ends_at = DateTime.new(2025, 6, 15, 16, 0)
    event.dress_code = "Tenue de cérémonie"
    event.position = 0
  end

  Event.find_or_create_by!(site: demo_site, name: "Cocktail") do |event|
    event.location = Location.first
    event.starts_at = DateTime.new(2025, 6, 15, 16, 0)
    event.ends_at = DateTime.new(2025, 6, 15, 18, 0)
    event.position = 1
  end

  Event.find_or_create_by!(site: demo_site, name: "Dîner & Soirée") do |event|
    event.location = Location.first
    event.starts_at = DateTime.new(2025, 6, 15, 18, 0)
    event.dress_code = "Costume / Robe de soirée"
    event.position = 2
  end

  # Create demo guests
  guests_data = [
    { first_name: "Pierre", last_name: "Dupont", email: "pierre@example.com", rsvp_status: :confirmed },
    { first_name: "Sophie", last_name: "Martin", email: "sophie@example.com", rsvp_status: :confirmed },
    { first_name: "Lucas", last_name: "Bernard", email: "lucas@example.com", rsvp_status: :pending },
    { first_name: "Emma", last_name: "Petit", email: "emma@example.com", rsvp_status: :declined },
    { first_name: "Hugo", last_name: "Leroy", email: "hugo@example.com", rsvp_status: :pending }
  ]

  guests_data.each do |guest_data|
    Guest.find_or_create_by!(site: demo_site, email: guest_data[:email]) do |guest|
      guest.assign_attributes(guest_data)
    end
  end

  puts "Created #{Guest.count} demo guests"

  # Create demo FAQ
  faqs_data = [
    { question: "Y a-t-il un parking ?", answer: "Oui, un parking gratuit est disponible sur place." },
    { question: "Les enfants sont-ils acceptés ?", answer: "Oui, les enfants sont les bienvenus !" },
    { question: "Quel est le dress code ?", answer: "Tenue de cérémonie pour l'église, costume/robe de soirée pour la réception." }
  ]

  faqs_data.each_with_index do |faq_data, index|
    Faq.find_or_create_by!(site: demo_site, question: faq_data[:question]) do |faq|
      faq.answer = faq_data[:answer]
      faq.position = index
    end
  end

  puts "Created #{Faq.count} demo FAQs"
end

puts "Seeding complete!"
