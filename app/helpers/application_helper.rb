module ApplicationHelper
  # Staff reports use a dashed outline and family-confirmed results a solid one, so they never look alike.
  def status_badge(concern)
    tag.span(concern.status_label, class: "badge badge-#{concern.status.to_s.dasherize}")
  end

  def role_badge(membership)
    tag.span(membership.role_label, class: "badge badge-role-#{membership.role}")
  end

  # Which drawing goes with a concern or signal, guessed from its words, so families never have to pick one.
  TOPIC_PATTERNS = {
    "cup" => /water|cup|drink/i,
    "glasses" => /glasses|spectacles/i,
    "hearing" => /hearing|\bears?\b/i,
    "cold" => /cold|warm|blanket|temperature/i,
    "pain" => /pain|knee|hurt|sore/i,
    "meals" => /meal|food|eat|lunch|dinner|breakfast/i,
    "bedding" => /\bbed|sheet|pillow/i
  }.freeze

  TILE_COLORS = {
    "cup" => "#fde2c4", "glasses" => "#d9efe0", "hearing" => "#e9e1f7", "cold" => "#cfdcf2", "drop" => "#d6e8fa",
    "pain" => "#fde0dc", "meals" => "#fff1c7", "bedding" => "#e4ecf7", "note" => "#ffffff"
  }.freeze

  # Four illustrated looks, given out in turn by account, so relatives in one family usually look different.
  AVATAR_LOOKS = [
    { bg: "#cfe0f3", skin: "#c98e62", hair: "#2e4372", shirt: "#4a78c2", hair_style: "short" },
    { bg: "#fde2c4", skin: "#e8b48a", hair: "#6b3f22", shirt: "#f2a65a", hair_style: "bob" },
    { bg: "#d9efe0", skin: "#f2c9a5", hair: "#8a8f99", shirt: "#1f6b4a", hair_style: "bun" },
    { bg: "#e9e1f7", skin: "#a86f4c", hair: "#1f2a44", shirt: "#7a52a8", hair_style: "curly" }
  ].freeze

  def topic_name(*words)
    text = words.compact.join(" ")
    TOPIC_PATTERNS.find { |_name, pattern| text.match?(pattern) }&.first || "note"
  end

  def concern_tile(concern, big: false)
    topic_tile(topic_name(concern.title, concern.signal_item&.need), big: big)
  end

  # Thirst gets a water drop on the Signal Card, the way families describe the need rather than the object.
  def signal_tile(signal)
    topic_tile(signal.need.match?(/thirst/i) ? "drop" : topic_name(signal.need))
  end

  def topic_tile(name, big: false)
    tag.span(render("shared/topic_icon", name: name), class: token_list("tile", big: big),
                                                       style: "background: #{TILE_COLORS.fetch(name)}")
  end

  def avatar(user, size: 44)
    render("shared/avatar", look: AVATAR_LOOKS[(user.id - 1) % AVATAR_LOOKS.size], size: size)
  end

  def mood_face(mood, size: 36)
    render("shared/mood_face", mood: mood, size: size)
  end

  # A friendly empty list: a small drawing next to the message, so a new family's pages don't look bare.
  def empty_state(message, art: "box")
    tag.div(class: "empty-state") { render("shared/empty_#{art}") + tag.p(message) }
  end

  # The family the toolbar points to: the one on screen, else the one looked at last
  # (if the person is still in it), else the first by name.
  def toolbar_resident
    return @resident if @resident&.persisted?

    families = current_user.residents
    families.find_by(id: session[:last_resident_id]) || families.order(:name).first
  end

  # A toolbar link marked as the current page. Most links also stay marked on the pages beneath them.
  def toolbar_link(label, path, icon, exact: false)
    active = exact ? current_page?(path) : request.path.start_with?(path)
    link_to(path, class: "toolbar-link", aria: { current: ("page" if active) }) do
      render("layouts/toolbar_icon", name: icon) + tag.span(label)
    end
  end

  def short_date(date)
    date.to_date.strftime("%B %-d, %Y")
  end
end
