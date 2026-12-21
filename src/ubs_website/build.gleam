// IMPORTS ---------------------------------------------------------------------

import filepath
import gleam/dict
import gleam/list
import gleam/result
import gleam/string
import lustre/element.{type Element}
import simplifile
import ubs_website/data/concert
import ubs_website/data/content.{type Content}
import ubs_website/data/language.{type Language}
import ubs_website/data/video
import ubs_website/error.{type Error}
import ubs_website/image
import ubs_website/meta/calendar
import ubs_website/meta/redirects
import ubs_website/meta/sitemap
import ubs_website/route.{type Route}
import ubs_website/site.{type Site}
import ubs_website/tailwind
import ubs_website/view/competition as competition_view
import ubs_website/view/concert as concert_view
import ubs_website/view/document
import ubs_website/view/musician as musician_view
import ubs_website/view/news as news_view
import ubs_website/view/page
import ubs_website/view/quote as quote_view
import ubs_website/view/video as video_view

// MAIN ------------------------------------------------------------------------

/// Read `content/`, render every page in both languages into `dist/`, copy
/// `assets/`, and compile the stylesheet.
///
pub fn main() -> Result(Nil, Error) {
  let site = site.from_environment()
  use content <- result.try(content.load("content"))
  run(site, content, "dist")
}

pub fn run(site: Site, content: Content, out: String) -> Result(Nil, Error) {
  use _ <- result.try(clear(out))
  use _ <- result.try(
    simplifile.copy_directory("assets", out)
    |> result.map_error(error.AssetsCouldNotBeCopied),
  )
  use _ <- result.try(copy_profile(out))
  use images <- result.try(image.process(
    assets: "assets",
    cache: "build/images",
    out:,
  ))
  use thumbnails <- result.try(image.process_youtube(
    video.without_image(content.videos),
    cache: "build/images",
    out:,
  ))
  let site = site.with_images(site, dict.merge(images, thumbnails))
  let pages = pages(site, content)
  use _ <- result.try(
    list.try_each(pages, fn(page) {
      let #(route, language, html) = page
      write_html(filepath.join(out, route.file(route, language)), html)
    }),
  )
  use _ <- result.try(write_html(
    filepath.join(out, "404.html"),
    document.not_found(site, content.settings),
  ))
  use _ <- result.try(redirects.check(out))
  let routes =
    pages
    |> list.map(fn(page) { page.0 })
    |> list.unique
  use _ <- result.try(write(
    filepath.join(out, "sitemap.xml"),
    sitemap.from_routes(site, routes),
  ))
  use _ <- result.try(
    list.try_each(language.all, fn(language) {
      write(
        filepath.join(out, string.drop_start(calendar.path(language), 1)),
        calendar.feed(site, language, content.concerts),
      )
    }),
  )
  use _ <- result.try(write(
    filepath.join(out, "robots.txt"),
    sitemap.robots(site),
  ))

  tailwind.run(input: "src/app.css", output: filepath.join(out, "css/site.css"))
}

/// The graphical profile, `docs/ubs-profile.html`, is published as it is at
/// `/grafisk-profil/`, with the logos it shows beside it, so the board and
/// designers can open it without the repository. The logos carry the same
/// names as in the press folder's logo kit.
///
fn copy_profile(out: String) -> Result(Nil, Error) {
  let folder = filepath.join(out, "grafisk-profil")
  use _ <- result.try(
    simplifile.create_directory_all(folder)
    |> result.map_error(error.OutputCouldNotBeWritten(folder, _)),
  )
  [
    #("docs/ubs-profile.html", "index.html"),
    #("docs/ubs-marke-rod.svg", "ubs-marke-rod.svg"),
    #("docs/ubs-marke-vit.svg", "ubs-marke-vit.svg"),
    #("docs/ubs-marke-svart.svg", "ubs-marke-svart.svg"),
    #("docs/ubs-logotyp-liggande-rod.svg", "ubs-logotyp-liggande-rod.svg"),
    #("docs/ubs-logotyp-liggande-vit.svg", "ubs-logotyp-liggande-vit.svg"),
    #("docs/ubs-logotyp-liggande-svart.svg", "ubs-logotyp-liggande-svart.svg"),
    #("docs/ubs-logotyp-staende-rod.svg", "ubs-logotyp-staende-rod.svg"),
    #("docs/ubs-logotyp-staende-vit.svg", "ubs-logotyp-staende-vit.svg"),
    #("docs/ubs-logotyp-staende-svart.svg", "ubs-logotyp-staende-svart.svg"),
  ]
  |> list.try_each(fn(file) {
    let #(source, name) = file
    simplifile.copy_file(source, filepath.join(folder, name))
    |> result.map_error(error.OutputCouldNotBeWritten(
      filepath.join(folder, name),
      _,
    ))
  })
}

/// Remove the previous build, so a page whose content was deleted is not
/// published again. A missing folder is fine.
///
fn clear(out: String) -> Result(Nil, Error) {
  case simplifile.delete(out) {
    Ok(Nil) | Error(simplifile.Enoent) -> Ok(Nil)
    Error(reason) -> Error(error.OutputCouldNotBeCleared(out, reason))
  }
}

fn write_html(path: String, html: Element(a)) -> Result(Nil, Error) {
  write(path, element.to_document_string(html))
}

fn write(path: String, contents: String) -> Result(Nil, Error) {
  simplifile.create_directory_all(filepath.directory_name(path))
  |> result.try(fn(_) { simplifile.write(path, contents) })
  |> result.map_error(error.OutputCouldNotBeWritten(path, _))
}

// PAGES -----------------------------------------------------------------------

fn pages(
  site: Site,
  content: Content,
) -> List(#(Route, Language, Element(Nil))) {
  use language <- list.flat_map(language.all)
  let pages = content.pages
  let settings = content.settings
  let render = fn(meta: document.Meta, body) {
    #(meta.route, language, document.view(site, settings, language, meta, body))
  }
  let general = fn(route, text, lead, sections) {
    let text = language.get(text, language)
    render(page.meta(text, route), page.view(text, lead:, sections:))
  }

  [
    {
      let home = language.get(pages.home, language)
      let meta = page.meta(home.text, route.Home)
      #(
        route.Home,
        language,
        document.view_with_banner(
          site,
          settings,
          language,
          meta,
          page.banner(site, home.banner),
          page.home_view(
            site,
            language,
            home,
            page.home_sections(
              site,
              language,
              content.concerts,
              content.news,
              content.quotes,
              content.videos,
            ),
          ),
        ),
      )
    },
    general(route.About, pages.about, [], [
      musician_view.about_section(site, language, content.musicians),
      quote_view.all_view(site, language, content.quotes),
    ]),
    general(route.Join, pages.join, [page.email_button(settings, language)], []),
    {
      let contact = language.get(pages.contact, language)
      render(
        page.meta(contact.text, route.Contact),
        page.view(
          contact.text,
          lead: [page.contact_details(settings, language)],
          sections: [
            page.booking_section(settings, language, contact.booking),
            page.press_section(site, settings, language, contact.press),
          ],
        ),
      )
    },
    {
      let text = language.get(pages.concerts, language)
      render(
        page.meta(text, route.Concerts),
        concert_view.list_view(site, language, text, content.concerts),
      )
    },
    render(
      news_view.list_meta(language),
      news_view.list_view(site, language, content.news),
    ),
    {
      let text = language.get(pages.competitions, language)
      render(
        page.meta(text, route.Competitions),
        competition_view.list_view(site, language, text, content.news),
      )
    },
    {
      let text = language.get(pages.videos, language)
      render(
        page.meta(text, route.Videos),
        video_view.list_view(site, language, text, content.videos, content.news),
      )
    },
    ..list.flatten([
      list.map(concert.past_years(content.concerts, site.today), fn(year) {
        render(
          concert_view.year_meta(language, year),
          concert_view.year_view(site, language, content.concerts, year),
        )
      }),
      list.map(content.concerts, fn(concert) {
        render(
          concert_view.detail_meta(language, concert),
          concert_view.detail_view(site, language, concert),
        )
      }),
      list.map(content.news, fn(item) {
        render(
          news_view.detail_meta(language, item),
          news_view.detail_view(site, language, item, content.videos),
        )
      }),
      list.map(content.musicians, fn(musician) {
        render(
          musician_view.detail_meta(language, musician),
          musician_view.detail_view(site, language, musician),
        )
      }),
    ])
  ]
}
