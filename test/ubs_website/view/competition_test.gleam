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
