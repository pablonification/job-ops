// Compact Blue: a dense sans-serif resume. Blue section titles over a rule,
// a three-column header, and role | company | date on one line per entry.
#let source = json(__RESUME_DATA_PATH__)

#let accent = rgb("#2453c7")
#let link-blue = rgb("#1a4fd6")

#set page(paper: __PAGE_PAPER__, margin: (x: 0.55in, y: 0.5in))
#set text(font: ("Carlito", "DejaVu Sans"), size: 10pt, lang: "en")
#set par(leading: 0.42em, spacing: 0.5em)
#set list(indent: 0.6em, body-indent: 0.9em, spacing: 0.42em, marker: [•])
#let blue-link(url, label) = link(url)[#underline(text(fill: link-blue, label))]

#let with-default(value, fallback) = if value == none { fallback } else { value }
#let text-of(value) = with-default(value, "")
#let list-of(value) = with-default(value, ())
#let field(item, key) = text-of(item.at(key, default: ""))
#let markup(value) = if type(value) == str and value != "" { eval(value, mode: "markup") } else { value }

// Entry links keep the text's colour with an underline; blue-link is for the header and project names.
#let link-or-text(label, url) = if url == "" { label } else { link(url)[#underline(label)] }
#let blue-or-text(label, url) = if url == "" { label } else { blue-link(url, label) }

#let titles = with-default(source.at("sectionTitles", default: (:)), (:))
#let title-of(key, fallback) = {
  let value = text-of(titles.at(key, default: ""))
  if value == "" { fallback } else { value }
}

#let section(title, body) = [
  #v(7pt)
  #block(breakable: false, sticky: true, below: 5pt, stack(
    spacing: 3pt,
    text(size: 13pt, weight: "bold", fill: accent)[#title],
    line(length: 100%, stroke: 0.8pt + accent),
  ))
  #body
]

#let bullets(entry) = {
  let items = list-of(entry.at("bullets", default: ()))
    .map(item => text-of(item))
    .filter(item => item != "")
  if items.len() > 0 {
    v(-1pt)
    list(..items.map(item => markup(item)))
  }
}

// role | company | date on one line, location centred under it.
#let entry-head(first, middle, last, below: "") = {
  grid(
    columns: (1fr, auto, 1fr),
    column-gutter: 8pt,
    align(left)[#strong(first)],
    align(center)[#strong(middle)],
    align(right)[#strong(last)],
  )
  if below != "" {
    v(-3pt)
    align(center)[#below]
  }
}

#let role-entry(entry, role, location) = block(breakable: true, above: 9pt)[
  #let company = link-or-text(field(entry, "title"), field(entry, "url"))
  #if role == "" {
    entry-head(company, "", field(entry, "date"), below: location)
  } else {
    entry-head(role, company, field(entry, "date"), below: location)
  }
  #bullets(entry)
]

// Experience carries role and location apart; volunteer has no role, and its subtitle is the location.
#let experience-entry(entry) = role-entry(entry, field(entry, "role"), field(entry, "location"))
#let volunteer-entry(entry) = role-entry(entry, "", field(entry, "subtitle"))

#let education-entry(entry) = block(above: 7pt)[
  #grid(
    columns: (1fr, auto),
    column-gutter: 8pt,
    {
      let degree = field(entry, "subtitle")
      let place = field(entry, "secondarySubtitle")
      let school = link-or-text(field(entry, "title"), field(entry, "url"))
      if degree != "" { strong(degree); [, ] }
      strong(school)
      if place != "" { [, ]; place }
    },
    align(right)[#strong(field(entry, "date"))],
  )
  #bullets(entry)
]

#let project-entry(entry) = block(breakable: true, above: 7pt)[
  #let name = blue-or-text(field(entry, "title"), field(entry, "url"))
  #let tools = field(entry, "subtitle")
  #grid(
    columns: (1fr, auto),
    column-gutter: 8pt,
    [#strong(name)#if tools != "" [ #text(style: "italic")[(#tools)]]],
    align(right)[#strong(field(entry, "date"))],
  )
  #bullets(entry)
]

// One line per item: bold title, then who gave it, then the date.
#let one-line(entry) = {
  let title = link-or-text(field(entry, "title"), field(entry, "url"))
  let by = field(entry, "subtitle")
  let date = field(entry, "date")
  strong(title)
  if by != "" { [, ]; by }
  if date != "" { " - "; strong(date) }
}

#let one-line-list(entries) = list(..entries.map(one-line))

#let label-rows(rows) = grid(
  columns: (auto, 1fr),
  column-gutter: 10pt,
  row-gutter: 0.42em,
  ..rows.map(((label, value)) => ([#strong(label)#if value not in (none, "") [:]], value)).flatten(),
)

// Header: location and contacts on the left, name in the middle, profiles on the right.
#let contacts = list-of(source.at("contactItems", default: ()))
#let profiles = list-of(source.at("profileItems", default: ()))
#let contact-line(item) = blue-or-text(field(item, "text"), field(item, "url"))
#let profile-line(item) = {
  let url = field(item, "url")
  let label = url.replace(regex("^https?://(www\.)?"), "").trim("/", at: end)
  if label == "" { label = field(item, "username") }
  if label == "" { label = field(item, "network") }
  blue-or-text(label, url)
}
#let phones = contacts.filter(item => field(item, "kind") == "phone")
#let others = contacts.filter(item => field(item, "kind") != "phone")
#let left-lines = (
  (if field(source, "location") != "" { (text-of(source.location),) } else { () })
    + others.map(contact-line)
)
#let right-lines = profiles.map(profile-line) + phones.map(contact-line)

#let picture = with-default(source.at("picture", default: (:)), (:))
#let picture-path = text-of(picture.at("renderPath", default: ""))
#if picture-path != "" and with-default(picture.at("hidden", default: true), true) == false {
  align(center)[#image(picture-path, width: with-default(picture.at("size", default: 80), 80) * 1pt)]
}

#grid(
  columns: (1fr, auto, 1fr),
  column-gutter: 10pt,
  align(left + horizon)[#left-lines.join(linebreak())],
  align(center + horizon)[
    #text(size: 20pt)[#field(source, "name")]
  ],
  align(right + horizon)[#right-lines.join(linebreak())],
)
#if field(source, "headline") != "" {
  align(center)[#text(size: 10.5pt)[#field(source, "headline")]]
}

#let summary = text-of(source.at("summary", default: ""))
#if summary != "" {
  section(title-of("summary", "Summary"), markup(summary))
}

#let custom-fields = list-of(source.at("customFieldItems", default: ()))

#let render-section(key) = {
  if key == "experience" {
    let items = list-of(source.at("experience", default: ()))
    if items.len() > 0 { section(title-of("experience", "Experience"), items.map(experience-entry).join()) }
  } else if key == "volunteer" {
    let items = list-of(source.at("volunteer", default: ()))
    if items.len() > 0 { section(title-of("volunteer", "Leadership Experience"), items.map(volunteer-entry).join()) }
  } else if key == "education" {
    let items = list-of(source.at("education", default: ()))
    if items.len() > 0 { section(title-of("education", "Education"), items.map(education-entry).join()) }
  } else if key == "projects" {
    let items = list-of(source.at("projects", default: ()))
    if items.len() > 0 {
      let all-one-line = items.all(item => list-of(item.at("bullets", default: ())).len() == 0)
      section(
        title-of("projects", "Projects"),
        if all-one-line { one-line-list(items) } else { items.map(project-entry).join() },
      )
    }
  } else if key == "skills" {
    let groups = list-of(source.at("skillGroups", default: ()))
    if groups.len() > 0 {
      section(
        title-of("skills", "Skills"),
        label-rows(groups.map(group => (field(group, "name"), list-of(group.at("keywords", default: ())).join(", ")))),
      )
    }
  } else if key == "languages" {
    let items = list-of(source.at("languages", default: ()))
    if items.len() > 0 {
      section(
        title-of("languages", "Languages"),
        items.map(item => {
          let fluency = field(item, "fluency")
          [#strong(field(item, "language"))#if fluency != "" [ (#fluency)]]
        }).join([, ]),
      )
    }
  } else if key == "interests" {
    let items = list-of(source.at("interests", default: ()))
    if items.len() > 0 {
      section(
        title-of("interests", "Interests"),
        label-rows(items.map(item => (field(item, "name"), list-of(item.at("keywords", default: ())).join(", ")))),
      )
    }
  } else if key == "profiles" {
    // Profiles already sit in the header.
    none
  } else if key in ("awards", "certifications", "publications", "references") {
    let items = list-of(source.at(key, default: ()))
    let fallback = (awards: "Awards", certifications: "Certifications", publications: "Publications", references: "References").at(key)
    if items.len() > 0 { section(title-of(key, fallback), one-line-list(items)) }
  }
}

#if custom-fields.len() > 0 {
  section(
    title-of("customFields", "Details"),
    custom-fields.map(item => {
      let title = field(item, "title")
      let value = link-or-text(field(item, "text"), field(item, "url"))
      if title == "" { value } else if title == field(item, "text") { strong(value) } else [#strong(title): #value]
    }).join(linebreak()),
  )
}

#let order = list-of(source.at("sectionOrder", default: ()))
#let order = if order.len() > 0 {
  order
} else {
  ("experience", "education", "skills", "projects", "awards", "certifications", "publications", "volunteer", "languages", "interests", "references")
}
#for key in order {
  render-section(key)
}
