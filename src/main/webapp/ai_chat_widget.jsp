<%-- Floating AI Chat Widget: only shown to Pro users --%>
<%-- Changed to dynamic include (jsp:include) — taglib must be declared here --%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:if test="${sessionScope.user.tier == 'Pro'}">

<style>
/* ── Floating AI Chat Widget ─────────────────────── */

/* The WRAPPER is the single fixed element — no position:fixed on children */
#aiFloatBtnWrap {
    position: fixed;
    bottom: 28px;
    right: 28px;
    z-index: 99999;
    width: 56px;
    height: 56px;
}

#aiFloatBtn {
    width: 56px;
    height: 56px;
    border-radius: 50%;
    background: linear-gradient(135deg, #0b6cb3 0%, #1a8de9 100%);
    color: #fff;
    border: none;
    cursor: pointer;
    box-shadow: 0 4px 18px rgba(11,108,179,0.45);
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 1.4rem;
    transition: transform 0.2s ease, box-shadow 0.2s ease;
    animation: aiPulse 2.5s infinite;
}
#aiFloatBtn:hover {
    transform: scale(1.1);
    box-shadow: 0 6px 24px rgba(11,108,179,0.6);
    animation: none;
}
@keyframes aiPulse {
    0%, 100% { box-shadow: 0 4px 18px rgba(11,108,179,0.45); }
    50%       { box-shadow: 0 4px 28px rgba(11,108,179,0.75), 0 0 0 8px rgba(11,108,179,0.12); }
}

/* Unread badge */
#aiFloatBadge {
    position: absolute;
    top: -2px; right: -2px;
    width: 16px; height: 16px;
    background: #ef4444;
    border-radius: 50%;
    border: 2px solid #fff;
    display: none;
}

/* ── Chat Popup ────────────────────────────────────── */
#aiChatPopup {
    position: fixed;
    bottom: 96px;
    right: 28px;
    width: 360px;
    height: 480px;
    background: #fff;
    border-radius: 18px;
    box-shadow: 0 20px 60px rgba(0,0,0,0.18), 0 4px 16px rgba(11,108,179,0.12);
    display: none;
    flex-direction: column;
    overflow: hidden;
    z-index: 99998;
    border: 1px solid rgba(11,108,179,0.12);
}
#aiChatPopup.open {
    display: flex;
    animation: aiPopIn 0.25s cubic-bezier(.34,1.56,.64,1);
}
@keyframes aiPopIn {
    from { opacity: 0; transform: translateY(20px) scale(0.95); }
    to   { opacity: 1; transform: translateY(0)   scale(1);    }
}

/* Header */
#aiChatHeader {
    background: linear-gradient(135deg, #0b6cb3 0%, #1a8de9 100%);
    color: #fff; padding: 14px 16px;
    display: flex; align-items: center; gap: 10px; flex-shrink: 0;
}
.ai-hdr-avatar {
    width: 36px; height: 36px; border-radius: 50%;
    background: rgba(255,255,255,0.2);
    display: flex; align-items: center; justify-content: center;
    font-size: 1rem; flex-shrink: 0;
}
.ai-hdr-info { flex: 1; }
.ai-hdr-info strong { display: block; font-size: 0.95rem; }
.ai-hdr-info span   { font-size: 0.75rem; opacity: 0.85; }
#aiChatCloseBtn {
    background: none; border: none;
    color: rgba(255,255,255,0.8); font-size: 1.2rem;
    cursor: pointer; padding: 2px 6px; border-radius: 6px;
    transition: background 0.15s, color 0.15s; line-height: 1;
}
#aiChatCloseBtn:hover { background: rgba(255,255,255,0.15); color: #fff; }

/* Messages */
#aiChatMessages {
    flex: 1; overflow-y: auto;
    padding: 14px 12px 8px;
    display: flex; flex-direction: column; gap: 10px;
    scroll-behavior: smooth;
}
#aiChatMessages::-webkit-scrollbar { width: 4px; }
#aiChatMessages::-webkit-scrollbar-thumb { background: #e2e8f0; border-radius: 4px; }

.ai-msg-row { display: flex; gap: 8px; align-items: flex-end; }
.ai-msg-row.user-row { flex-direction: row-reverse; }
.ai-msg-av {
    width: 28px; height: 28px; border-radius: 50%;
    background: #e8f1fb; color: #0b6cb3;
    display: flex; align-items: center; justify-content: center;
    font-size: 0.75rem; flex-shrink: 0;
}
.ai-msg-row.user-row .ai-msg-av { background: #0b6cb3; color: #fff; }
.ai-msg-bubble {
    max-width: 76%; padding: 8px 12px;
    border-radius: 14px 14px 14px 4px;
    font-size: 0.85rem; line-height: 1.5;
    color: #1e293b; background: #f1f5fc; word-break: break-word;
}
.ai-msg-row.user-row .ai-msg-bubble {
    background: #0b6cb3; color: #fff;
    border-radius: 14px 14px 4px 14px;
}
.ai-msg-time { font-size: 0.68rem; color: #94a3b8; margin-top: 2px; }
.ai-msg-row.user-row .ai-msg-time { text-align: right; }

/* Typing dots */
.ai-typing { display: flex; align-items: center; gap: 3px; padding: 6px 2px; }
.ai-dot {
    width: 5px; height: 5px; border-radius: 50%; background: #0b6cb3;
    animation: aiDot 1.4s infinite ease-in-out both;
}
.ai-dot:nth-child(1) { animation-delay: -0.32s; }
.ai-dot:nth-child(2) { animation-delay: -0.16s; }
@keyframes aiDot {
    0%, 80%, 100% { transform: scale(0); opacity: 0.5; }
    40%           { transform: scale(1); opacity: 1;   }
}

/* Input bar */
#aiChatInputBar {
    padding: 10px 12px; border-top: 1px solid #e2e8f0;
    display: flex; gap: 8px; align-items: center;
    flex-shrink: 0; background: #fff;
}
#aiChatInput {
    flex: 1; border: 1px solid #e2e8f0; border-radius: 20px;
    padding: 8px 14px; font-size: 0.85rem; outline: none;
    transition: border-color 0.2s; font-family: 'Inter', sans-serif;
    background: #fff; color: #1e293b;
}
#aiChatInput:focus { border-color: #0b6cb3; }
#aiSendBtn {
    width: 36px; height: 36px; border-radius: 50%;
    background: #0b6cb3; color: #fff; border: none; cursor: pointer;
    display: flex; align-items: center; justify-content: center;
    font-size: 0.9rem; flex-shrink: 0;
    transition: background 0.2s, transform 0.15s;
}
#aiSendBtn:hover { background: #0958a0; transform: scale(1.08); }
</style>

<%-- Markup: JS will move these directly under <body> at runtime --%>
<div id="aiFloatBtnWrap">
    <button id="aiFloatBtn" title="AI Assistant" onclick="toggleAiChat()">
        <i class="fa-solid fa-robot"></i>
    </button>
    <span id="aiFloatBadge"></span>
</div>

<div id="aiChatPopup">
    <div id="aiChatHeader">
        <div class="ai-hdr-avatar"><i class="fa-solid fa-robot"></i></div>
        <div class="ai-hdr-info">
            <strong>AI Weather Assistant</strong>
            <span>&#x1F7E2; Online &middot; Pro</span>
        </div>
        <button id="aiChatCloseBtn" onclick="toggleAiChat()" title="Close">
            <i class="fa-solid fa-xmark"></i>
        </button>
    </div>
    <div id="aiChatMessages"></div>
    <div id="aiChatInputBar">
        <input id="aiChatInput" type="text" placeholder="Ask about weather, rainfall..." autocomplete="off">
        <button id="aiSendBtn" title="Send"><i class="fa-solid fa-paper-plane"></i></button>
    </div>
</div>

<script>
(function () {
    var opened = false, greeted = false;
    var uname = '${sessionScope.user.username}';

    function ts() {
        return new Date().toTimeString().slice(0, 5);
    }
    function esc(s) { var d = document.createElement('div'); d.textContent = s; return d.innerHTML; }
    function fmt(t) { return /<[a-z]/i.test(t) ? t : t.replace(/\n/g, '<br>'); }

    function push(who, text) {
        var box = document.getElementById('aiChatMessages');
        var isU = who === 'user';
        box.insertAdjacentHTML('beforeend',
            '<div class="ai-msg-row' + (isU ? ' user-row' : '') + '">' +
            '<div class="ai-msg-av"><i class="fa-solid fa-' + (isU ? 'user' : 'robot') + '"></i></div>' +
            '<div><div class="ai-msg-bubble">' + (isU ? esc(text) : fmt(text)) + '</div>' +
            '<div class="ai-msg-time">' + ts() + '</div></div></div>');
        box.scrollTop = box.scrollHeight;
    }

    function showDots() {
        var box = document.getElementById('aiChatMessages');
        box.insertAdjacentHTML('beforeend',
            '<div class="ai-msg-row ai-tr"><div class="ai-msg-av"><i class="fa-solid fa-robot"></i></div>' +
            '<div class="ai-msg-bubble" style="padding:10px 14px;">' +
            '<div class="ai-typing"><div class="ai-dot"></div><div class="ai-dot"></div><div class="ai-dot"></div></div>' +
            '</div></div>');
        box.scrollTop = box.scrollHeight;
    }
    function hideDots() { document.querySelectorAll('#aiChatMessages .ai-tr').forEach(function(r){r.remove();}); }

    function send() {
        var inp = document.getElementById('aiChatInput');
        var msg = inp.value.trim(); if (!msg) return;
        push('user', msg); inp.value = ''; showDots();
        var x = new XMLHttpRequest();
        x.open('POST', 'ChatbotServlet', true);
        x.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
        x.onload = function() { hideDots(); push('bot', x.status === 200 ? x.responseText : '<span style="color:#ef4444">Error. Please try again.</span>'); };
        x.onerror = function() { hideDots(); push('bot', '<span style="color:#ef4444">Cannot connect to server.</span>'); };
        x.send('message=' + encodeURIComponent(msg));
    }

    window.toggleAiChat = function() {
        var p = document.getElementById('aiChatPopup');
        opened = !opened;
        document.getElementById('aiFloatBadge').style.display = 'none';
        if (opened) {
            p.classList.add('open');
            if (!greeted) {
                greeted = true;
                push('bot', 'Hello <b>' + esc(uname) + '</b>! I am your AI Weather Assistant &#x1F31F;<br>Ask me about <strong>rainfall forecasts</strong>, flood risk, or anything weather-related!');
            }
            setTimeout(function(){ document.getElementById('aiChatInput').focus(); }, 150);
        } else {
            p.classList.remove('open');
        }
    };

    /* ─── Move both elements to <html> so position:fixed is never broken
           by body's CSS transform (like the fadeIn animation).          ─── */
    function init() {
        var wrap  = document.getElementById('aiFloatBtnWrap');
        var popup = document.getElementById('aiChatPopup');
        var htmlEl = document.documentElement;
        if (wrap  && wrap.parentNode  !== htmlEl) htmlEl.appendChild(wrap);
        if (popup && popup.parentNode !== htmlEl) htmlEl.appendChild(popup);

        document.getElementById('aiChatInput').addEventListener('keydown', function(e){
            if (e.key === 'Enter') { e.preventDefault(); send(); }
        });
        document.getElementById('aiSendBtn').addEventListener('click', send);
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', init);
    } else {
        init();
    }
}());
</script>

</c:if>
