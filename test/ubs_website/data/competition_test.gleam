import gleam/list
import gleam/option.{type Option, None, Some}
import ubs_website/data/competition.{
  type Competition, Competition, Gold, SwedishChampionship, WorldMusicContest,
}
import ubs_website/data/entry
import ubs_website/error

fn read(front_matter: String) -> Result(Option(Competition), error.Error) {
  let assert Ok(item) =
    entry.parse("news.sv.md", "+++\n" <> front_matter <> "\n+++\nText")
  competition.from_entry(item)
}

pub fn item_without_competition_test() -> Nil {
  assert read("title = \"Nyhet\"") == Ok(None)
}

pub fn whole_points_and_place_test() -> Nil {
  assert read(
      "[competition]\nevent = \"sm\"\ncity = \"Linköping\"\nplace = 1\npoints = 97",
    )
    == Ok(
      Some(Competition(
        event: SwedishChampionship,
        city: "Linköping",
        place: Some(1),
        entrants: None,
        points: Some(97.0),
        award: None,
      )),
    )
}

pub fn award_and_decimal_points_test() -> Nil {
  assert read(
      "[competition]\nevent = \"vm\"\ncity = \"Kerkrade\"\naward = \"gold\"\npoints = 88.5",
    )
    == Ok(
      Some(Competition(
        event: WorldMusicContest,
        city: "Kerkrade",
        place: None,
        entrants: None,
        points: Some(88.5),
        award: Some(Gold),
      )),
    )
}

pub fn unknown_event_names_the_field_test() -> Nil {
  assert read("[competition]\nevent = \"nm\"\ncity = \"Oslo\"")
    == Error(error.ContentInvalidField(
      "news.sv.md (competition)",
      "event",
      "sm, em or vm",
    ))
}

pub fn missing_city_test() -> Nil {
  assert read("[competition]\nevent = \"em\"")
    == Error(error.ContentMissingField("news.sv.md (competition)", "city"))
}

pub fn every_key_round_trips_test() -> Nil {
  list.each(competition.events, fn(event) {
    assert competition.event_from_key(competition.event_to_key(event))
      == Ok(event)
  })
  list.each(competition.awards, fn(award) {
    assert competition.award_from_key(competition.award_to_key(award))
      == Ok(award)
  })
}

pub fn place_below_one_test() -> Nil {
  assert read("[competition]\nevent = \"sm\"\ncity = \"Linköping\"\nplace = 0")
    == Error(error.ContentInvalidField(
      "news.sv.md (competition)",
      "place",
      "a placing from 1",
    ))
}

pub fn entrants_test() -> Nil {
  let assert Ok(Some(result)) =
    read(
      "[competition]\nevent = \"em\"\ncity = \"Oslo\"\nplace = 6\nentrants = 7",
    )
  assert result.entrants == Some(7)
}

pub fn fewer_entrants_than_the_placing_test() -> Nil {
  assert read(
      "[competition]\nevent = \"em\"\ncity = \"Oslo\"\nplace = 8\nentrants = 7",
    )
    == Error(error.ContentInvalidField(
      "news.sv.md (competition)",
      "entrants",
      "at least the placing",
    ))
}

pub fn entrants_without_a_placing_test() -> Nil {
  assert read(
      "[competition]\nevent = \"vm\"\ncity = \"Kerkrade\"\nentrants = 23",
    )
    == Error(error.ContentInvalidField(
      "news.sv.md (competition)",
      "entrants",
      "given only together with a placing",
    ))
}

pub fn medal_only_at_the_world_music_contest_test() -> Nil {
  assert read(
      "[competition]\nevent = \"em\"\ncity = \"Oslo\"\nplace = 6\naward = \"gold\"",
    )
    == Error(error.ContentInvalidField(
      "news.sv.md (competition)",
      "award",
      "given only for the World Music Contest",
    ))
}

pub fn no_medal_at_sm_test() -> Nil {
  assert read(
      "[competition]\nevent = \"sm\"\ncity = \"Linköping\"\nplace = 1\naward = \"gold\"",
    )
    == Error(error.ContentInvalidField(
      "news.sv.md (competition)",
      "award",
      "given only for the World Music Contest",
    ))
}
