import ubs_website/image

pub fn widescreen_crops_the_bars_off_a_four_by_three_image_test() -> Nil {
  assert image.widescreen(width: 480, height: 360) == #(45, 270)
  assert image.widescreen(width: 640, height: 480) == #(60, 360)
}

pub fn widescreen_keeps_a_sixteen_by_nine_image_whole_test() -> Nil {
  assert image.widescreen(width: 1280, height: 720) == #(0, 720)
  assert image.widescreen(width: 1280, height: 600) == #(0, 600)
}
