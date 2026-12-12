import gleam/option.{Some}
import ubs_website/data/competition.{Competition, EuropeanChampionship, Gold}
import ubs_website/data/language.{English, Swedish}
import ubs_website/view/competition as competition_view

pub fn swedish_places_test() -> Nil {
  assert competition_view.place(1, Swedish) == "1:a plats"
  assert competition_view.place(2, Swedish) == "2:a plats"
  assert competition_view.place(3, Swedish) == "3:e plats"
  assert competition_view.place(11, Swedish) == "11:e plats"
  assert competition_view.place(22, Swedish) == "22:a plats"
}

pub fn english_places_test() -> Nil {
  assert competition_view.place(1, English) == "1st place"
  assert competition_view.place(3, English) == "3rd place"
  assert competition_view.place(12, English) == "12th place"
  assert competition_view.place(23, English) == "23rd place"
}

pub fn points_test() -> Nil {
  assert competition_view.points(97.0, Swedish) == "97"
  assert competition_view.points(88.5, Swedish) == "88,5"
  assert competition_view.points(91.08, English) == "91.08"
}

pub fn result_with_entrants_test() -> Nil {
  let result =
    Competition(
      event: EuropeanChampionship,
      city: "Oslo",
      place: Some(6),
      entrants: Some(7),
      points: Some(91.0),
      award: Some(Gold),
    )
  assert competition_view.result_text(result, Swedish) == "Guld, 6:e plats av 7"
  assert competition_view.result_text(result, English) == "Gold, 6th place of 7"
}
