// ===============================================
// MENU NO CELULAR
// Em telas pequenas o menu lateral fica escondido e abre pelo botão ☰ da
// barra do topo. Ele fecha ao escolher uma opção, ao tocar no fundo escuro,
// no botão ✕ ou ao apertar Esc. No computador nada disso aparece.
// ===============================================

const menuMobile = {
    botao: document.getElementById("botaoMenu"),
    fechar: document.getElementById("fecharMenu"),
    fundo: document.getElementById("menuFundo"),
    lateral: document.getElementById("menuLateral")
};

function menuEstaAberto() {
    return document.body.classList.contains("menu-aberto");
}

function abrirMenuMobile() {
    document.body.classList.add("menu-aberto");
    menuMobile.fundo.hidden = false;
    menuMobile.botao.setAttribute("aria-expanded", "true");
    menuMobile.botao.setAttribute("aria-label", "Fechar menu");
    menuMobile.fechar.focus();
}

function fecharMenuMobile() {
    if (!menuEstaAberto()) return;
    document.body.classList.remove("menu-aberto");
    menuMobile.fundo.hidden = true;
    menuMobile.botao.setAttribute("aria-expanded", "false");
    menuMobile.botao.setAttribute("aria-label", "Abrir menu");
}

if (menuMobile.botao && menuMobile.lateral) {
    menuMobile.botao.addEventListener("click", () =>
        menuEstaAberto() ? fecharMenuMobile() : abrirMenuMobile());
    menuMobile.fechar.addEventListener("click", () => {
        fecharMenuMobile();
        menuMobile.botao.focus();
    });
    menuMobile.fundo.addEventListener("click", fecharMenuMobile);

    // Escolher uma página do menu fecha o menu
    menuMobile.lateral.querySelectorAll(".menu a").forEach(link =>
        link.addEventListener("click", fecharMenuMobile));

    document.addEventListener("keydown", evento => {
        if (evento.key === "Escape" && menuEstaAberto()) {
            fecharMenuMobile();
            menuMobile.botao.focus();
        }
    });

    // Se a tela ficar larga (ex.: girar o tablet), o menu volta ao normal
    window.matchMedia("(min-width: 901px)").addEventListener("change", evento => {
        if (evento.matches) fecharMenuMobile();
    });
}
