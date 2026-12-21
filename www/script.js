// Navigation locale sans recréer les graphiques ou perdre le calcul en cours.
document.documentElement.lang = "fr";
function afficherPage(id) {
  document.querySelectorAll(".page").forEach(p => p.classList.toggle("visible",p.id==="page"+id));
  document.querySelectorAll(".nav-item").forEach(b => b.classList.toggle("actif",b.dataset.page===String(id)));
  const titre=document.getElementById("page"+id).dataset.title;
  ["titre","chemin"].forEach(k=>document.getElementById(k).textContent=titre);
  document.getElementById("vers_calcul").style.display=String(id)==="4"?"none":"";
  document.body.classList.remove("ouvert");
  window.scrollTo(0,0);
  setTimeout(()=>{window.dispatchEvent(new Event("resize"));
    if(window.jQuery) window.jQuery("#page"+id).trigger("shown.bs.tab");
    if(window.MathJax?.typesetPromise) MathJax.typesetPromise([document.getElementById("page"+id)]);
  },60);
}
document.addEventListener("click",e=>{
  const cible=e.target.closest("[data-page]");
  if(cible) afficherPage(cible.dataset.page);
  else if(e.target.closest("#vers_calcul")) afficherPage(4);
  else if(e.target.closest("#burger")) document.body.classList.toggle("ouvert");
  else if(!e.target.closest("#menu")) document.body.classList.remove("ouvert");
});
document.addEventListener("toggle",()=>window.dispatchEvent(new Event("resize")),true);
document.addEventListener("keydown",e=>{if(e.key==="Escape")document.body.classList.remove("ouvert")});
function configurer(){
  Shiny.addCustomMessageHandler("occupation",occupe=>{
    ["lancer","comparer","reset","instance","algo"].forEach(k=>{document.getElementById(k).disabled=occupe});
  });
}
if (window.Shiny) configurer(); else document.addEventListener("DOMContentLoaded",configurer);
