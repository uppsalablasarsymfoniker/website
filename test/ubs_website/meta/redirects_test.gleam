import simplifile
import ubs_website/error
import ubs_website/meta/redirects.{Redirect}

const out = "build/test-content/redirects"

fn setup(redirects: String) -> Nil {
  let _ = simplifile.delete(out)
  let assert Ok(_) = simplifile.create_directory_all(out <> "/konserter/a")
  let assert Ok(_) = simplifile.write(out <> "/konserter/a/index.html", "")
  let assert Ok(_) = simplifile.write(out <> "/index.html", "")
  let assert Ok(_) = simplifile.write(out <> "/_redirects", redirects)
  Nil
}

pub fn comments_and_blank_lines_are_skipped_test() -> Nil {
  assert redirects.parse("# note\n\n/a/ /b/ 301\n/c\t/d/\n")
    == Ok([
      Redirect(line: 3, source: "/a/", target: "/b/"),
      Redirect(line: 4, source: "/c", target: "/d/"),
    ])
}

pub fn redirects_to_pages_pass_test() -> Nil {
  setup("/gammal/ /konserter/a/ 301\n/x/ /#topp 301\n/category/* / 301\n")
  assert redirects.check(out) == Ok(Nil)
}

pub fn redirect_to_a_missing_page_fails_test() -> Nil {
  setup("/gammal/ /konserter/b/ 301\n")
  assert redirects.check(out)
    == Error(error.RedirectToMissingPage(1, "/konserter/b/"))
}

pub fn redirect_from_a_page_fails_test() -> Nil {
  setup("# a\n/konserter/a/ / 301\n")
  assert redirects.check(out)
    == Error(error.RedirectHidesPage(2, "/konserter/a/"))
}

pub fn line_cloudflare_would_drop_fails_test() -> Nil {
  assert redirects.parse("/a/\n") == Error(error.RedirectMalformed(1))
  assert redirects.parse("/a/ /b/ 31\n") == Error(error.RedirectMalformed(1))
  assert redirects.parse("/a/ /b/ 301 # note\n")
    == Error(error.RedirectMalformed(1))
}

pub fn duplicate_source_fails_test() -> Nil {
  setup("/x/ / 301\n/x/ /konserter/a/ 301\n")
  assert redirects.check(out) == Error(error.RedirectDuplicate(2, "/x/"))
}

pub fn source_without_slash_hiding_a_page_fails_test() -> Nil {
  setup("/konserter/a / 301\n")
  assert redirects.check(out)
    == Error(error.RedirectHidesPage(1, "/konserter/a"))
}

pub fn splat_targets_are_not_checked_test() -> Nil {
  setup("/en/konserter/* /en/concerts/:splat 301\n")
  assert redirects.check(out) == Ok(Nil)
}
