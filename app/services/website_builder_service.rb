# frozen_string_literal: true

class WebsiteBuilderService
  attr_reader :site, :provider

  FALLBACK_TEMPLATES = {
    elegant: "elegant_classic",
    boheme: "boheme_romantic",
    moderne: "modern_minimal",
    champetre: "rustic_provence"
  }.freeze

  def initialize(site, provider: nil)
    @site = site
    @provider = provider
  end

  def generate(options = {})
    use_ai = options.fetch(:use_ai, true)
    sections = options[:sections] || Ai::Generators::WebsiteGenerator::SECTIONS
    style_preferences = build_style_preferences(options)

    if use_ai && ai_available?
      generate_with_ai(sections, style_preferences)
    else
      generate_from_template(style_preferences)
    end
  end

  def generate_section(section_name, options = {})
    style_preferences = build_style_preferences(options)

    if ai_available?
      generator = Ai::Generators::WebsiteGenerator.new(site: site, provider: provider)
      generator.generate_section(section_name, context: { style_preferences: style_preferences })
    else
      load_template_section(section_name, style_preferences)
    end
  end

  def generate_streaming(options = {}, &block)
    sections = options[:sections] || Ai::Generators::WebsiteGenerator::SECTIONS
    style_preferences = build_style_preferences(options)

    generator = Ai::Generators::WebsiteGenerator.new(site: site, provider: provider)
    generator.call(context: { sections: sections, style_preferences: style_preferences }, stream: true, &block)
  end

  def build_full_page(html_sections, css_sections)
    <<~HTML
      <!DOCTYPE html>
      <html lang="fr">
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>#{site.couple_names} - Notre Mariage</title>
        <meta name="description" content="Site de mariage de #{site.couple_names}">

        <!-- Fonts -->
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=#{(site.custom_fonts&.dig("heading") || "Playfair+Display").gsub(" ", "+")}&family=#{(site.custom_fonts&.dig("body") || "Lato").gsub(" ", "+")}&display=swap" rel="stylesheet">

        <style>
          :root {
            --color-primary: #{site.custom_colors&.dig("primary") || "#2C3E50"};
            --color-secondary: #{site.custom_colors&.dig("secondary") || "#ECF0F1"};
            --color-accent: #{site.custom_colors&.dig("accent") || "#C9A959"};
            --font-heading: '#{site.custom_fonts&.dig("heading") || "Playfair Display"}', serif;
            --font-body: '#{site.custom_fonts&.dig("body") || "Lato"}', sans-serif;
          }

          * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
          }

          body {
            font-family: var(--font-body);
            color: var(--color-primary);
            line-height: 1.6;
          }

          h1, h2, h3, h4, h5, h6 {
            font-family: var(--font-heading);
          }

          #{css_sections}
        </style>
      </head>
      <body>
        #{html_sections}

        <script>
          // Smooth scroll for anchor links
          document.querySelectorAll('a[href^="#"]').forEach(anchor => {
            anchor.addEventListener('click', function (e) {
              e.preventDefault();
              document.querySelector(this.getAttribute('href')).scrollIntoView({
                behavior: 'smooth'
              });
            });
          });

          // Countdown timer
          const weddingDate = new Date('#{site.wedding_date}T#{site.wedding_time || "12:00"}:00');
          function updateCountdown() {
            const now = new Date();
            const diff = weddingDate - now;

            if (diff > 0) {
              const days = Math.floor(diff / (1000 * 60 * 60 * 24));
              const hours = Math.floor((diff % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60));
              const minutes = Math.floor((diff % (1000 * 60 * 60)) / (1000 * 60));
              const seconds = Math.floor((diff % (1000 * 60)) / 1000);

              const countdownEl = document.getElementById('countdown');
              if (countdownEl) {
                countdownEl.innerHTML = `
                  <div class="countdown-item"><span class="countdown-number">${days}</span><span class="countdown-label">Jours</span></div>
                  <div class="countdown-item"><span class="countdown-number">${hours}</span><span class="countdown-label">Heures</span></div>
                  <div class="countdown-item"><span class="countdown-number">${minutes}</span><span class="countdown-label">Minutes</span></div>
                  <div class="countdown-item"><span class="countdown-number">${seconds}</span><span class="countdown-label">Secondes</span></div>
                `;
              }
            }
          }

          setInterval(updateCountdown, 1000);
          updateCountdown();
        </script>
      </body>
      </html>
    HTML
  end

  private

  def ai_available?
    Ai::ProviderFactory.available_providers.any?
  rescue StandardError
    false
  end

  def generate_with_ai(sections, style_preferences)
    generator = Ai::Generators::WebsiteGenerator.new(site: site, provider: provider)
    result = generator.call(context: { sections: sections, style_preferences: style_preferences })

    {
      html: result[:html],
      css: result[:css],
      full_page: build_full_page(result[:html], result[:css]),
      generated_by: :ai
    }
  end

  def generate_from_template(style_preferences)
    template_name = FALLBACK_TEMPLATES[site.template&.category&.to_sym] || "elegant_classic"
    template = load_template(template_name, style_preferences)

    {
      html: template[:html],
      css: template[:css],
      full_page: build_full_page(template[:html], template[:css]),
      generated_by: :template
    }
  end

  def load_template(template_name, style_preferences)
    {
      html: fallback_html,
      css: fallback_css(style_preferences)
    }
  end

  def load_template_section(section_name, style_preferences)
    {
      html: fallback_section_html(section_name),
      css: fallback_section_css(section_name)
    }
  end

  def build_style_preferences(options)
    {
      primary_color: options[:primary_color] || site.custom_colors&.dig("primary"),
      secondary_color: options[:secondary_color] || site.custom_colors&.dig("secondary"),
      accent_color: options[:accent_color] || site.custom_colors&.dig("accent"),
      heading_font: options[:heading_font] || site.custom_fonts&.dig("heading"),
      body_font: options[:body_font] || site.custom_fonts&.dig("body"),
      style: options[:style] || site.template&.category
    }
  end

  def fallback_html
    <<~HTML
      <section id="hero" class="hero">
        <div class="hero-content">
          <h1 class="couple-names">#{site.partner1_name} & #{site.partner2_name}</h1>
          <p class="wedding-date">#{site.wedding_date&.strftime("%d %B %Y")}</p>
          <div id="countdown" class="countdown"></div>
        </div>
      </section>

      <section id="story" class="story">
        <div class="container">
          <h2>Notre Histoire</h2>
          <p>#{site.story || "Notre belle histoire d'amour..."}</p>
        </div>
      </section>

      <section id="message" class="message">
        <div class="container">
          <h2>Bienvenue</h2>
          <p>#{site.message || "Nous sommes ravis de vous inviter à célébrer notre union..."}</p>
        </div>
      </section>

      #{events_html}
      #{locations_html}
      #{gallery_html}
      #{rsvp_html}
      #{faq_html}

      <footer id="footer" class="footer">
        <div class="container">
          <p class="couple-names">#{site.couple_names}</p>
          <p class="wedding-date">#{site.wedding_date&.strftime("%d.%m.%Y")}</p>
        </div>
      </footer>
    HTML
  end

  def events_html
    return "" if site.events.empty?

    events = site.events.map do |event|
      <<~HTML
        <div class="event-card">
          <h3>#{event.name}</h3>
          <p class="event-time">#{event.starts_at&.strftime("%H:%M")}</p>
          <p class="event-location">#{event.location&.name}</p>
          #{event.dress_code ? "<p class=\"event-dress\">#{event.dress_code}</p>" : ""}
        </div>
      HTML
    end.join("\n")

    <<~HTML
      <section id="events" class="events">
        <div class="container">
          <h2>Programme</h2>
          <div class="events-grid">
            #{events}
          </div>
        </div>
      </section>
    HTML
  end

  def locations_html
    return "" if site.locations.empty?

    locations = site.locations.map do |loc|
      <<~HTML
        <div class="location-card">
          <h3>#{loc.name}</h3>
          <p>#{loc.address}</p>
          <p>#{loc.postal_code} #{loc.city}</p>
        </div>
      HTML
    end.join("\n")

    <<~HTML
      <section id="location" class="location">
        <div class="container">
          <h2>Lieu</h2>
          <div class="locations-grid">
            #{locations}
          </div>
        </div>
      </section>
    HTML
  end

  def gallery_html
    return "" if site.gallery_images.empty?

    <<~HTML
      <section id="gallery" class="gallery">
        <div class="container">
          <h2>Galerie</h2>
          <div class="gallery-grid">
            <!-- Gallery images will be loaded dynamically -->
          </div>
        </div>
      </section>
    HTML
  end

  def rsvp_html
    <<~HTML
      <section id="rsvp" class="rsvp">
        <div class="container">
          <h2>Confirmez votre présence</h2>
          <form class="rsvp-form" id="rsvp-form">
            <div class="form-group">
              <input type="text" name="first_name" placeholder="Prénom" required>
            </div>
            <div class="form-group">
              <input type="text" name="last_name" placeholder="Nom" required>
            </div>
            <div class="form-group">
              <input type="email" name="email" placeholder="Email" required>
            </div>
            <div class="form-group">
              <select name="rsvp_status" required>
                <option value="">Serez-vous présent ?</option>
                <option value="confirmed">Oui, avec plaisir !</option>
                <option value="declined">Malheureusement non</option>
                <option value="maybe">Je ne sais pas encore</option>
              </select>
            </div>
            <div class="form-group">
              <textarea name="dietary_requirements" placeholder="Régime alimentaire / Allergies"></textarea>
            </div>
            <button type="submit" class="btn-submit">Envoyer</button>
          </form>
        </div>
      </section>
    HTML
  end

  def faq_html
    return "" if site.faqs.empty?

    faqs = site.faqs.map do |faq|
      <<~HTML
        <div class="faq-item">
          <h3 class="faq-question">#{faq.question}</h3>
          <p class="faq-answer">#{faq.answer}</p>
        </div>
      HTML
    end.join("\n")

    <<~HTML
      <section id="faq" class="faq">
        <div class="container">
          <h2>Questions fréquentes</h2>
          <div class="faq-list">
            #{faqs}
          </div>
        </div>
      </section>
    HTML
  end

  def fallback_css(style_preferences)
    <<~CSS
      .hero {
        min-height: 100vh;
        display: flex;
        align-items: center;
        justify-content: center;
        text-align: center;
        background: linear-gradient(135deg, var(--color-primary), var(--color-secondary));
        color: white;
      }

      .hero-content {
        padding: 2rem;
      }

      .couple-names {
        font-size: 3rem;
        margin-bottom: 1rem;
      }

      .wedding-date {
        font-size: 1.5rem;
        opacity: 0.9;
      }

      .countdown {
        display: flex;
        justify-content: center;
        gap: 2rem;
        margin-top: 2rem;
      }

      .countdown-item {
        text-align: center;
      }

      .countdown-number {
        display: block;
        font-size: 2.5rem;
        font-family: var(--font-heading);
      }

      .countdown-label {
        font-size: 0.875rem;
        text-transform: uppercase;
        opacity: 0.8;
      }

      .container {
        max-width: 1200px;
        margin: 0 auto;
        padding: 0 1.5rem;
      }

      section {
        padding: 5rem 0;
      }

      section h2 {
        text-align: center;
        font-size: 2.5rem;
        margin-bottom: 3rem;
        color: var(--color-primary);
      }

      .story, .message {
        background: var(--color-secondary);
      }

      .story p, .message p {
        max-width: 800px;
        margin: 0 auto;
        text-align: center;
        font-size: 1.125rem;
        line-height: 1.8;
      }

      .events-grid, .locations-grid {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
        gap: 2rem;
      }

      .event-card, .location-card {
        background: white;
        padding: 2rem;
        border-radius: 1rem;
        box-shadow: 0 4px 20px rgba(0,0,0,0.1);
        text-align: center;
      }

      .event-card h3, .location-card h3 {
        color: var(--color-primary);
        margin-bottom: 1rem;
      }

      .event-time {
        color: var(--color-accent);
        font-size: 1.25rem;
        font-weight: bold;
      }

      .gallery-grid {
        display: grid;
        grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
        gap: 1rem;
      }

      .rsvp {
        background: var(--color-secondary);
      }

      .rsvp-form {
        max-width: 500px;
        margin: 0 auto;
      }

      .form-group {
        margin-bottom: 1.5rem;
      }

      .form-group input,
      .form-group select,
      .form-group textarea {
        width: 100%;
        padding: 1rem;
        border: 2px solid transparent;
        border-radius: 0.5rem;
        font-family: var(--font-body);
        font-size: 1rem;
        transition: border-color 0.3s;
      }

      .form-group input:focus,
      .form-group select:focus,
      .form-group textarea:focus {
        outline: none;
        border-color: var(--color-accent);
      }

      .btn-submit {
        width: 100%;
        padding: 1rem 2rem;
        background: var(--color-primary);
        color: white;
        border: none;
        border-radius: 0.5rem;
        font-size: 1rem;
        font-family: var(--font-body);
        cursor: pointer;
        transition: background 0.3s;
      }

      .btn-submit:hover {
        background: var(--color-accent);
      }

      .faq-list {
        max-width: 800px;
        margin: 0 auto;
      }

      .faq-item {
        margin-bottom: 1.5rem;
        padding: 1.5rem;
        background: white;
        border-radius: 0.5rem;
        box-shadow: 0 2px 10px rgba(0,0,0,0.05);
      }

      .faq-question {
        color: var(--color-primary);
        margin-bottom: 0.5rem;
      }

      .faq-answer {
        color: #666;
      }

      .footer {
        background: var(--color-primary);
        color: white;
        text-align: center;
        padding: 3rem 0;
      }

      .footer .couple-names {
        font-size: 1.5rem;
      }

      @media (max-width: 768px) {
        .couple-names {
          font-size: 2rem;
        }

        .countdown {
          flex-wrap: wrap;
          gap: 1rem;
        }

        section h2 {
          font-size: 2rem;
        }
      }
    CSS
  end

  def fallback_section_html(section_name)
    send("#{section_name}_html") rescue "<section id=\"#{section_name}\">Section #{section_name}</section>"
  end

  def fallback_section_css(section_name)
    "##{section_name} { padding: 5rem 0; }"
  end
end
