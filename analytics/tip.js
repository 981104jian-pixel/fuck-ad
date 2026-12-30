/* In-page tip modal. No libraries, no cookies, no localStorage.
   User values are assigned via textContent only (no innerHTML).
   Empty endpoint → modal still opens with "준비 중" + GitHub Issues fallback. */
(function(){
  var GH="https://github.com/981104jian-pixel/fuck-ad/issues";
  var s=document.currentScript;
  var ep=((s&&s.getAttribute("data-tip-endpoint"))||window.FUCKAD_TIP_ENDPOINT||"").trim();
  var NAME_MAX=100, CLAIM_MAX=300, URL_MAX=500;

  function el(tag, attrs, text){
    var n=document.createElement(tag);
    if(attrs){
      Object.keys(attrs).forEach(function(k){
        if(k==="className")n.className=attrs[k];
        else n.setAttribute(k, attrs[k]);
      });
    }
    if(text!=null)n.textContent=text;
    return n;
  }

  function injectCss(){
    if(document.getElementById("fuckad-tip-css"))return;
    var css=document.createElement("style");
    css.id="fuckad-tip-css";
    css.textContent=
      "#fuckad-tip-bg{position:fixed;inset:0;background:rgba(0,0,0,.55);z-index:9998;display:none}"+
      "#fuckad-tip-bg.is-open{display:block}"+
      "#fuckad-tip-box{position:fixed;z-index:9999;left:50%;top:12%;transform:translateX(-50%);width:min(440px,calc(100vw - 24px));background:#111214;color:#F7F8F8;border:1px solid #222428;border-radius:10px;padding:16px 16px 14px;font:14px/1.45 ui-sans-serif,system-ui,sans-serif;box-shadow:0 12px 40px rgba(0,0,0,.4)}"+
      "#fuckad-tip-box h2{margin:0 0 8px;font-size:16px}"+
      "#fuckad-tip-box p,#fuckad-tip-box label{margin:0 0 8px;color:#8A8F98;font-size:12.5px}"+
      "#fuckad-tip-box input,#fuckad-tip-box textarea{width:100%;box-sizing:border-box;background:#08090A;color:#F7F8F8;border:1px solid #222428;border-radius:6px;padding:8px;margin:0 0 10px;font:inherit}"+
      "#fuckad-tip-box textarea{min-height:72px;resize:vertical}"+
      "#fuckad-tip-hp{position:absolute;left:-9999px;opacity:0;height:0;width:0}"+
      "#fuckad-tip-actions{display:flex;gap:8px;justify-content:flex-end;margin-top:4px}"+
      "#fuckad-tip-box button{border:1px solid #222428;background:#08090A;color:#F7F8F8;border-radius:6px;padding:7px 12px;cursor:pointer;font:inherit}"+
      "#fuckad-tip-submit{background:#FF3B30;border-color:#FF3B30;color:#fff}"+
      "#fuckad-tip-msg{min-height:1.2em;font-size:12.5px;margin:4px 0 8px}"+
      "#fuckad-tip-msg.ok{color:#3dd68c}"+
      "#fuckad-tip-msg.err{color:#FF3B30}"+
      "#fuckad-tip-fallback a{color:#8A8F98}";
    document.head.appendChild(css);
  }

  var root, msgEl, nameEl, claimEl, urlEl, hpEl, fallbackEl;

  function build(){
    if(root)return;
    injectCss();
    var bg=el("div",{id:"fuckad-tip-bg"});
    var box=el("div",{id:"fuckad-tip-box",role:"dialog","aria-modal":"true","aria-labelledby":"fuckad-tip-title"});
    box.appendChild(el("h2",{id:"fuckad-tip-title"},"제보"));
    box.appendChild(el("p",null,"페이지를 떠나지 않고 접수합니다. 제보 원문은 격리되며, 허용 출처에서 재확인한 사실만 반영됩니다."));
    fallbackEl=el("p",{id:"fuckad-tip-fallback"});
    box.appendChild(fallbackEl);
    var f=el("form",{id:"fuckad-tip-form",autocomplete:"off"});
    f.appendChild(el("label",{"for":"fuckad-tip-name"},"상품명 또는 상품 URL *"));
    nameEl=el("input",{id:"fuckad-tip-name",name:"product",maxlength:String(NAME_MAX),required:"required"});
    f.appendChild(nameEl);
    f.appendChild(el("label",{"for":"fuckad-tip-claim"},"의심 내용 한 줄 *"));
    claimEl=el("textarea",{id:"fuckad-tip-claim",name:"claim",maxlength:String(CLAIM_MAX),required:"required"});
    f.appendChild(claimEl);
    f.appendChild(el("label",{"for":"fuckad-tip-url"},"근거 링크 (선택, https만)"));
    urlEl=el("input",{id:"fuckad-tip-url",name:"source_url",maxlength:String(URL_MAX),placeholder:"https://"});
    f.appendChild(urlEl);
    hpEl=el("input",{id:"fuckad-tip-hp",name:"website",tabindex:"-1",autocomplete:"off"});
    f.appendChild(hpEl);
    msgEl=el("div",{id:"fuckad-tip-msg",role:"status"});
    f.appendChild(msgEl);
    var actions=el("div",{id:"fuckad-tip-actions"});
    var cancel=el("button",{type:"button",id:"fuckad-tip-cancel"},"닫기");
    var submit=el("button",{type:"submit",id:"fuckad-tip-submit"},"접수");
    actions.appendChild(cancel);
    actions.appendChild(submit);
    f.appendChild(actions);
    box.appendChild(f);
    bg.appendChild(box);
    document.body.appendChild(bg);
    root=bg;
    cancel.addEventListener("click",close);
    bg.addEventListener("click",function(e){if(e.target===bg)close();});
    document.addEventListener("keydown",function(e){if(e.key==="Escape"&&bg.classList.contains("is-open"))close();});
    f.addEventListener("submit",onSubmit);
  }

  function setMsg(text, kind){
    msgEl.className="";
    if(kind)msgEl.className=kind;
    msgEl.textContent=text||"";
  }

  function open(e){
    if(e){e.preventDefault();e.stopPropagation();}
    build();
    fallbackEl.textContent="";
    while(fallbackEl.firstChild)fallbackEl.removeChild(fallbackEl.firstChild);
    if(!ep){
      fallbackEl.appendChild(document.createTextNode("제보 접수 기능 준비 중. GitHub Issue로도 보낼 수 있습니다: "));
      var a=el("a",{href:GH,target:"_blank",rel:"noopener"},GH);
      fallbackEl.appendChild(a);
    }
    setMsg("", "");
    nameEl.value=""; claimEl.value=""; urlEl.value=""; hpEl.value="";
    root.classList.add("is-open");
    nameEl.focus();
  }

  function close(){
    if(root)root.classList.remove("is-open");
  }

  function onSubmit(e){
    e.preventDefault();
    var product=nameEl.value.trim();
    var claim=claimEl.value.trim();
    var evidence=urlEl.value.trim();
    if(!product||!claim){setMsg("상품명/URL과 의심 내용은 필수입니다.","err");return;}
    if(product.length>NAME_MAX||claim.length>CLAIM_MAX||evidence.length>URL_MAX){
      setMsg("글자 수 제한을 넘었습니다.","err");return;
    }
    if(evidence && evidence.slice(0,8)!=="https://"){
      setMsg("근거 링크는 https:// 만 허용합니다.","err");return;
    }
    if(!ep){
      setMsg("접수 API가 아직 없습니다. 아래 GitHub 링크로 보내 주세요.","err");
      return;
    }
    var payload={claim:claim,website:hpEl.value||""};
    if(/^https:\/\//i.test(product)) payload.product_url=product;
    else payload.product_name=product;
    if(evidence) payload.source_url=evidence;
    fetch(ep,{
      method:"POST",
      headers:{"content-type":"application/json"},
      body:JSON.stringify(payload),
      mode:"cors",
      credentials:"omit"
    }).then(function(res){
      if(res.status===204||res.ok){setMsg("접수됐습니다.","ok");nameEl.value="";claimEl.value="";urlEl.value="";}
      else if(res.status===429)setMsg("오늘은 접수가 너무 많습니다. 잠시 후 다시 시도해 주세요.","err");
      else if(res.status===413)setMsg("내용이 너무 깁니다.","err");
      else setMsg("접수에 실패했습니다. GitHub Issue로도 보낼 수 있습니다.","err");
    }).catch(function(){
      setMsg("네트워크 오류입니다. GitHub Issue로도 보낼 수 있습니다.","err");
    });
  }

  document.addEventListener("click",function(ev){
    var a=ev.target&&ev.target.closest&&ev.target.closest("a");
    if(!a)return;
    var href=a.getAttribute("href")||"";
    if(href.indexOf("github.com/981104jian-pixel/fuck-ad/issues")!==-1){
      open(ev);
    }
  },true);

  window.fuckadOpenTip=open;
})();
