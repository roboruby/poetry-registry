// Import and register all your controllers from the importmap via controllers/**/*_controller
import { application } from "controllers/application"
import { eagerLoadControllersFrom, lazyLoadControllersFrom } from "@hotwired/stimulus-loading"
import { registerPoetryControllers } from "@poetry/controllers"
registerPoetryControllers(application)
import { registerPoetryChartsControllers } from "@poetry/charts"
registerPoetryChartsControllers(application)
import { registerPoetryMotionControllers } from "@poetry/motion"
registerPoetryMotionControllers(application)
import { registerPoetryIslandControllers } from "@poetry/island"
registerPoetryIslandControllers(application)
// The pilot host loads every controller under controllers/, as a host
// does by default. A demo saved by script/export_demos says what it is
// in a meta tag and loads a controller when an element first names it,
// so a visitor fetches that demo's controllers and not every item's.
// Poetry's own are registered above, so neither way asks for them.
if (document.querySelector('meta[name="poetry-demo"][content="saved"]')) {
  lazyLoadControllersFrom("controllers", application)
} else {
  eagerLoadControllersFrom("controllers", application)
}
