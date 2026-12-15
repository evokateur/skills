# YAML CV Tailoring Guide

## Format and content

Use the Obsidian connector for both sources. Neither is edited.

- **Format template:** `areas/job-search/yaml-cv.md`. Its YAML block follows
  cv-joint's current CV schema. Copy its field names, nesting, and note
  structure. Don't use its content as the source for the CV.
- **Content:** a base CV chosen by the freelancer. List
  `areas/job-search/cv-joint/cvs/` and ask which base CV to start from,
  unless the conversation already names one. Read its `curriculum-vitae.md`,
  the cv-joint Markdown rendering of the CV. If the note is missing, report it
  and ask for another base CV.

Map the rendering back to the template's fields. Section headings name the
fields, and lists keep their order. The header line holds `contact` in this
order: city and state, email, phone, then `linkedin` and `github` when
present. Copy dates exactly as written. The rendering omits locations for
additional experience, so take those from the template when the entry matches,
and omit them otherwise.

Use the fit assessment to decide which experience to emphasize. Save the
tailored copy as `yaml-cv.md` in the resolved posting directory alongside
`proposal-notes.md`. Read any existing copy before updating it.

## Fields to tailor when present

- **`profession`** — Use a headline that describes the freelancer's actual
  work in terms the client recognizes. Avoid claiming a title, credential,
  or seniority based solely on the posting.
- **`core_expertise`** — Lead with the capabilities that best support the
  client's desired outcome.
- **`qualifications`** — Write a short paragraph connecting
  the strongest relevant experience to the work. Preserve distinctions
  between direct experience and transferable skills.
- **`responsibilities`** — Within each role, move the most relevant
  contributions first. Expand them with supported details or results
  from that role and shorten less relevant bullets.
- **`areas_of_expertise`** — Prioritize relevant tools, methods, and domains.
  Use the posting's terminology where it describes the same skill accurately.

Keep historical job titles (including `title` in `additional_experience`),
employers, and dates intact. Resolve conflicts between the CV and other
sources before adding disputed details.

## Pagination

If the rendered CV breaks awkwardly across pages, trim repetition and
the least relevant bullets first. Preserve the strongest evidence for the
posting's essential requirements.
