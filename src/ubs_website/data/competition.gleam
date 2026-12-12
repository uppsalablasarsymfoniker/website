//// A competition result, kept on the news item that reports it
//// (docs/decisions/0017-competitions-as-news-with-results.md). Written in the
//// Swedish file only, as a `[competition]` table:
////
//// ```toml
//// [competition]
//// event = "sm"
//// city = "Linköping"
//// place = 1
//// entrants = 6
//// points = 97
//// ```

// IMPORTS ---------------------------------------------------------------------

import gleam/option.{type Option, None, Some}
import gleam/result
import ubs_website/data/entry.{type Entry}
import ubs_website/error.{type Error}

// TYPES -----------------------------------------------------------------------

pub type Competition {
  Competition(
    event: Event,
    city: String,
    /// The placing in the class, when the competition ranks.
    place: Option(Int),
    /// How many orchestras competed in the class, for "7th of 9".
    entrants: Option(Int),
    points: Option(Float),
    /// The World Music Contest's medal for a points band. The site shows a
    /// medal for no other competition: the EM gives none, and SM is told by
    /// its placing.
    award: Option(Award),
  )
}

pub type Event {
  /// SM i blåsmusik.
  SwedishChampionship
  /// The European Championship for Wind Orchestras (ECWO).
  EuropeanChampionship
  /// The World Music Contest in Kerkrade (VM).
  WorldMusicContest
}

pub type Award {
  Gold
  Silver
  Bronze
}

// CONSTANTS -------------------------------------------------------------------

pub const events = [SwedishChampionship, EuropeanChampionship, WorldMusicContest]

pub const awards = [Gold, Silver, Bronze]

// CONSTRUCTORS ----------------------------------------------------------------

/// The news item's `[competition]` table, if it has one.
///
pub fn from_entry(item: Entry) -> Result(Option(Competition), Error) {
  use table <- result.try(entry.optional_table(item, "competition"))
  case table {
    None -> Ok(None)
    Some(table) -> {
      use key <- result.try(entry.string(table, "event"))
      use event <- result.try(
        event_from_key(key)
        |> result.replace_error(error.ContentInvalidField(
          table.path,
          "event",
          "sm, em or vm",
        )),
      )
      use city <- result.try(entry.string(table, "city"))
      use place <- result.try(entry.optional_int(table, "place"))
      use place <- result.try(case place {
        Some(place) if place < 1 ->
          Error(error.ContentInvalidField(
            table.path,
            "place",
            "a placing from 1",
          ))
        Some(_) | None -> Ok(place)
      })
      use entrants <- result.try(entry.optional_int(table, "entrants"))
      use entrants <- result.try(case entrants, place {
        Some(entrants), Some(place) if entrants < place ->
          Error(error.ContentInvalidField(
            table.path,
            "entrants",
            "at least the placing",
          ))
        // Shown only as "7th of 9", so a count without a placing would be lost.
        Some(_), None ->
          Error(error.ContentInvalidField(
            table.path,
            "entrants",
            "given only together with a placing",
          ))
        Some(_), Some(_) | None, _ -> Ok(entrants)
      })
      use points <- result.try(entry.optional_number(table, "points"))
      use award_key <- result.try(entry.optional_string(table, "award"))
      use award <- result.try(case award_key {
        None -> Ok(None)
        Some(key) ->
          award_from_key(key)
          |> result.map(Some)
          |> result.replace_error(error.ContentInvalidField(
            table.path,
            "award",
            "gold, silver or bronze",
          ))
      })

      use award <- result.try(case event, award {
        EuropeanChampionship, Some(_) | SwedishChampionship, Some(_) ->
          Error(error.ContentInvalidField(
            table.path,
            "award",
            "given only for the World Music Contest",
          ))
        EuropeanChampionship, None
        | SwedishChampionship, None
        | WorldMusicContest, _
        -> Ok(award)
      })

      Ok(Some(Competition(event:, city:, place:, entrants:, points:, award:)))
    }
  }
}

// CONVERSIONS -----------------------------------------------------------------

/// The key stored in the file and offered by the CMS.
///
pub fn event_to_key(event: Event) -> String {
  case event {
    SwedishChampionship -> "sm"
    EuropeanChampionship -> "em"
    WorldMusicContest -> "vm"
  }
}

pub fn event_from_key(key: String) -> Result(Event, Nil) {
  case key {
    "sm" -> Ok(SwedishChampionship)
    "em" -> Ok(EuropeanChampionship)
    "vm" -> Ok(WorldMusicContest)
    _ -> Error(Nil)
  }
}

pub fn award_to_key(award: Award) -> String {
  case award {
    Gold -> "gold"
    Silver -> "silver"
    Bronze -> "bronze"
  }
}

pub fn award_from_key(key: String) -> Result(Award, Nil) {
  case key {
    "gold" -> Ok(Gold)
    "silver" -> Ok(Silver)
    "bronze" -> Ok(Bronze)
    _ -> Error(Nil)
  }
}
