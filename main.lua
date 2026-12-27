require "import"import "android.widget.*"import "android.view.*"import "android.app.*"import "android.os.Bundle"import "android.view.accessibility.AccessibilityNodeInfo"import "android.view.WindowManager"import "android.content.Intent"import "android.speech.RecognizerIntent"import "android.speech.SpeechRecognizer"import "android.speech.RecognitionListener"import "android.content.Context"import "android.net.Uri"local current_version=3.0
local version_text="3.0"local rawBase="https://raw.githubusercontent.com/tkspro99-ctrl/diamond-AI-voice-typeing/main/"local update_version_url=rawBase.."version.txt"local update_script_url=rawBase.."main.lua"local flags,groqPrefs,pickModel,stopMic,showError,saveConfig,triggerFeedback,getAppProfile,getChatScreenContext,applyDictionary,processOffline,replyLang,parseReplies,processWithAI,processAudioWithAI,triggerAutoSend,getTargetNode,pasteToNode,openLanguageSelector,sttTag,openLocaleSelector,openModelSettings,keyAsk,keyVerdict,openApiSettings,openButtonSettings,openTLearningManager,openDictionaryManager,checkScriptUpdate,cmdOn,cmdCustom,cmdSet,editCmd,openCmdSettings,openWhatsNew,readChat,openAboutAndInstructions,openSmartReplyOptions,openSettings,openTypingInterface
groqPrefs={"openai/gpt-oss-120b","openai/gpt-oss-20b","qwen/qwen3.8-27b","qwen/qwen3-32b"}function pickModel(ids,cached,prefs)if not ids then return nil end
local function has(x)for i=1,#ids do if ids[i]==x then return true end end
return false
end
if cached and cached~="" and has(cached) then return cached end
for i=1,#prefs do if has(prefs[i]) then return prefs[i] end end
local best=nil
for i=1,#ids do
local id=ids[i]local low=id:lower()if not(low:find("guard") or low:find("whisper") or low:find("tts") or low:find("embed") or low:find("rerank") or low:find("safeguard") or low:find("playai") or low:find("moderation")) then
if low:find("gpt%-oss") or low:find("qwen") or low:find("llama") or low:find("mixtral") or low:find("gemma") or low:find("deepseek") or low:find("kimi") or low:find("moonshot") then
if not best or id<best then best=id end
end
end
end
return best
end
function flags(w)pcall(function()w.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)w.clearFlags(WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE)end)end
function showError(title,detail,spoken)if spoken then pcall(function() service.speak(spoken) end) end
pcall(function()local lay={LinearLayout,orientation="vertical",padding="16dp",{TextView,text=title},{ScrollView,layout_weight=1,{TextView,id="tv_err",text=detail,textIsSelectable=true}},{LinearLayout,orientation="horizontal",{Button,id="btn_err_copy",text="COPY",layout_weight=1},{Button,id="btn_err_close",text="CLOSE",layout_weight=1}}}_G.errDlg=LuaDialog(service); _G.errDlg.setView(loadlayout(lay)); _G.errDlg.show()pcall(function() flags(_G.errDlg.getWindow()) end)btn_err_copy.onClick=function() pcall(function() service.copy(title..". "..detail) end); pcall(function() service.speak("Copied") end) end
btn_err_close.onClick=function() pcall(function() _G.errDlg.dismiss() end) end
end)end
local script_file_name="main.lua"if _G.AIVoiceMainDlg and _G.AIVoiceMainDlg.isShowing() then pcall(function() _G.AIVoiceMainDlg.dismiss() end) end
if _G.AIVoiceTypeDlg and _G.AIVoiceTypeDlg.isShowing() then pcall(function() _G.AIVoiceTypeDlg.dismiss() end) end
local languageMap={}for n,c in([[Afrikaans=af|Albanian=sq|Amharic=am|Arabic=ar|Armenian=hy|Assamese=as|Azerbaijani=az|Basque=eu|
Belarusian=be|Bengali=bn|Bhojpuri=bho|Bosnian=bs|Bulgarian=bg|Burmese=my|Catalan=ca|Cebuano=ceb|
Chinese=zh|Corsican=co|Croatian=hr|Czech=cs|Danish=da|Dogri=doi|Dutch=nl|English=en|Esperanto=eo|
Estonian=et|Filipino=fil|Finnish=fi|French=fr|Galician=gl|Georgian=ka|German=de|Greek=el|
Gujarati=gu|Haitian Creole=ht|Hausa=ha|Hawaiian=haw|Hebrew=he|Hindi=hi|Hinglish=hi|Hmong=hmn|
Hungarian=hu|Icelandic=is|Igbo=ig|Indonesian=id|Italian=it|Japanese=ja|Javanese=jv|Kannada=kn|
Kazakh=kk|Khmer=km|Konkani=gom|Korean=ko|Kurdish=ku|Kyrgyz=ky|Lao=lo|Latin=la|Latvian=lv|
Lithuanian=lt|Luxembourgish=lb|Macedonian=mk|Maithili=mai|Malagasy=mg|Malay=ms|Malayalam=ml|
Maltese=mt|Maori=mi|Marathi=mr|Mongolian=mn|Nepali=ne|Norwegian=no|Odia=or|Pashto=ps|Persian=fa|
Polish=pl|Portuguese=pt|Punjabi=pa|Romanian=ro|Russian=ru|Samoan=sm|Sanskrit=sa|Scots Gaelic=gd|
Serbian=sr|Shona=sn|Sindhi=sd|Sinhala=si|Slovak=sk|Slovenian=sl|Somali=so|Spanish=es|Sundanese=su|
Swahili=sw|Swedish=sv|Tajik=tg|Tamil=ta|Tatar=tt|Telugu=te|Thai=th|Turkish=tr|Turkmen=tk|
Ukrainian=uk|Urdu=ur|Uyghur=ug|Uzbek=uz|Vietnamese=vi|Welsh=cy|Xhosa=xh|Yiddish=yi|Yoruba=yo|
Zulu=zu]]):gmatch("([^=|]+)=([^|]+)") do languageMap[n:match("^%s*(.-)%s*$")]=c:match("^%s*(.-)%s*$") end
local langList={}; for k,v in pairs(languageMap) do table.insert(langList,k) end; table.sort(langList)local regionDefaults={hi="hi-IN",en="en-IN"}local function speechTag(name)local t=sttTag()if t~="" then return t end
local code=languageMap[name]if not code then return "en-IN" end
if code:find("-") then return code end
return regionDefaults[code] or code
end
local voiceCmds={["Hindi"]={prev_char={"पिछला कैरेक्टर डिलीट","पिछला अक्षर डिलीट"},next_char={"अगला कैरेक्टर डिलीट","अगला अक्षर डिलीट"},prev_line={"आखरी लाइन मिटाओ","पिछली लाइन मिटाओ"},next_line={"अगली लाइन मिटाओ"},prev_para={"पिछला पैराग्राफ मिटाओ"},next_para={"अगला पैराग्राफ मिटाओ"},del_last={"आखरी शब्द मिटाओ"},clear={"सब डिलीट","क्लियर","सब मिटाओ"},new_para={"नया पैराग्राफ","नये पैराग्राफ"},copy={"सब कॉपी करो","कॉपी ऑल"},send={"सेंड कर दो","भेज दो"}},["Default"]={prev_char={"delete previous character","delete last character"},next_char={"delete next character","delete next letter"},prev_line={"delete previous line","delete last line"},next_line={"delete next line"},prev_para={"delete previous paragraph"},next_para={"delete next paragraph"},del_last={"delete last word","remove last word"},clear={"clear all","delete all","clear text"},new_para={"new paragraph"},copy={"copy all","copy text"},send={"send message","send it"}}}local function checkVoiceCommand(spokenText,lang,cmdType)if not cmdOn() then return false end
local st=spokenText:lower()local c=cmdCustom(cmdType)if c~="" and st:sub(1,#c:lower())==c:lower() then return true end
local cmds=voiceCmds[lang] or voiceCmds["Default"]for _,list in ipairs({cmds[cmdType] or {},voiceCmds["Default"][cmdType] or {}}) do
for _,cmd in ipairs(list) do local p=cmd:lower(); if st:sub(1,#p)==p then return true end end
end
return false
end
local prefs=service.getSharedPreferences("AIVoiceSmartConfig_v8",Context.MODE_PRIVATE)local config={}local strDef={ai_model="Free AI (No Key Needed)",groq_api_key="",dg_api_key="",source_lang="Hindi",target_lang="English",text_style="Default (Smart Auto-Correct)",user_dict="Text=Text",t_learning="Fix grammar based on context.",groq_model=""}local boolDef={emoji=false,trans=false,offline=false,use_sound=true,use_vibrate=true,auto_send=false,smart_reply=true,ai_correct=false,cont=false,app_profile=false,auto_punct=true,auto_newline=false}for k,v in pairs(strDef) do config[k]=prefs.getString(k,v) end
for k,v in pairs(boolDef) do config[k]=prefs.getBoolean(k,v) end
config.polish=prefs.getInt("polish",0)local function charLen(w)local n=0
for i=1,#w do local b=w:byte(i); if b<128 or b>191 then n=n+1 end end
return n
end
local function scriptOf(w)local b=w:byte(1) or 65
if b<128 then return 0 end
if b>223 then local n=(w:byte(2) or 0)-163; if n>0 and n<19 then return math.ceil(n/2) end end
if b>215 and b<220 then return 10 end
return 11
end
local knownW={}for v in(config.user_dict.."|"):gmatch("=([^|]*)|") do
if v:match("%S") then knownW[v]=true end
end
for w in("है|और|नहीं|मैं|आप|को|में|से|का|की|के|कर"):gmatch("[^|]+") do knownW[w]=true end
local stopAll={}for w in("stop listening|रुको|रूको|रुक जाओ|सुनना बंद|ruko|رکو|رک جاؤ|থামো|থামুন|நிறுத்து|ఆపు|ನಿಲ್ಲಿಸು|നിർത്തുക|અટકો|थांबा|ਰੁਕੋ|ଅଟକ"):gmatch("[^|]+") do stopAll[#stopAll+1]=w:lower() end
local function isStop(st)local t=st:lower():match("^%s*(.-)%s*$")local c=prefs.getString("stop_word",""):match("^%s*(.-)%s*$"):lower()if c~="" and t==c then return true end
for i=1,#stopAll do if t==stopAll[i] then return true end end
return false
end
local function writeWord(st)local t=st:lower():match("^%s*(.-)%s*$")return t:match("^write%s+(.+)$") or t:match("^(.+)%s+likho$") or t:match("^(.+)%s+likhein$") or t:match("^(.+)%s+लिखो$") or t:match("^(.+)%s+लिखें$")end
local ignored_update_version=prefs.getFloat("ignored_update_version",0.0)local installed_update_version=prefs.getFloat("installed_update_version",0.0)if prefs.getString("build_tag","")~="v31f" then
pcall(function() prefs.edit().putString("build_tag","v31f").commit() end)pcall(function() service.speak("New fixed version loaded.") end)end
pcall(function()local st=prefs.getString("update_state","")if st~="" then
local kind,ver,len,upath=st:match("^(%a+)|([^|]*)|([^|]*)|(.*)$")local msg=nil
if kind=="saved" then
msg="Last update: saved, version "..tostring(ver).."."elseif kind=="writing" then
local paths={}if type(debug)=="table" and type(debug.getinfo)=="function" then
local s2=tostring(debug.getinfo(1,"S").source or ""):gsub("^@","")if s2:find("/",1,true) then paths[#paths+1]=s2 end
end
if upath and upath~="" then paths[#paths+1]=upath end
local matched=false
for i=1,#paths do
local got=nil
pcall(function()local f=io.open(paths[i],"r")if f then got=f:read("*a"); f:close() end
end)if got and #got==tonumber(len or 0) and got:find("current_version",1,true) then matched=true end
end
if matched then
msg="Update to version "..tostring(ver).." is installed."pcall(function() prefs.edit().putFloat("installed_update_version",tonumber(ver) or 0).commit() end)else
msg="Last update did not finish. Version "..tostring(version_text).." is still running."end
elseif kind=="failed" then
msg="Last update failed. "..tostring(ver).."."end
if msg then pcall(function() service.speak(msg) end) end
pcall(function() prefs.edit().putString("update_state","").commit() end)end
end)function saveConfig()local editor=prefs.edit()for _,k in ipairs({"ai_model","groq_api_key","dg_api_key","source_lang","target_lang","text_style","user_dict","t_learning","groq_model"}) do editor.putString(k,config[k]) end
for _,k in ipairs({"emoji","trans","offline","use_sound","use_vibrate","auto_send","smart_reply","app_profile","ai_correct","cont","auto_punct","auto_newline"}) do editor.putBoolean(k,config[k]) end
editor.putInt("polish",config.polish)editor.commit()end
function triggerFeedback(action)local act=action; local snd=config.use_sound; local vib=config.use_vibrate
task(10,function() pcall(function()import "android.media.ToneGenerator"; import "android.media.AudioManager"; import "android.content.Context"local vibrator=service.getSystemService(Context.VIBRATOR_SERVICE)if vib then if act=="start" then vibrator.vibrate(50) elseif act=="stop" then vibrator.vibrate(100) elseif act=="success" then vibrator.vibrate(150) end end
if snd then
local toneGen=ToneGenerator(AudioManager.STREAM_SYSTEM,100); local tone=ToneGenerator.TONE_PROP_BEEP
if act=="start" then tone=ToneGenerator.TONE_PROP_BEEP elseif act=="stop" then tone=ToneGenerator.TONE_PROP_BEEP2 elseif act=="success" then tone=ToneGenerator.TONE_PROP_ACK end
toneGen.startTone(tone,150)task(600,function() pcall(function() toneGen.release() end) end)end
end) end)end
function getAppProfile()if not config.app_profile then return config.text_style end
local root=service.getRootInActiveWindow(); local pkg=root and tostring(root.getPackageName() or ""):lower() or ""if pkg:find("whatsapp") or pkg:find("telegram") or pkg:find("instagram") then return "Friendly & Casual"elseif pkg:find("gmail") or pkg:find("mail") or pkg:find("linkedin") then return "Professional & Formal" end
return config.text_style
end
function getChatScreenContext()local root=service.getRootInActiveWindow(); if not root then return "" end
local texts={}; local function extractText(node,depth)if not node or depth>30 or #texts>400 then return end
if node.getClassName() and tostring(node.getClassName()):find("TextView") then
local txt=tostring(node.getText() or "")if txt~="" and #txt>2 then table.insert(texts,txt) end
end; local n=0; pcall(function() n=node.getChildCount() end)for i=0,n-1 do extractText(node.getChild(i),depth+1) end
end; extractText(root,0); local contextStr=""; local count=#texts
if count>0 then local startIdx=math.max(1,count-3); for i=startIdx,count do contextStr=contextStr.." ["..texts[i].."]" end end
return contextStr
end
function applyDictionary(rawText)local map={}for w,r in config.user_dict:gmatch("([^|=]+)=([^|]+)") do
local k=w:match("^%s*(.-)%s*$")local v=r:match("^%s*(.-)%s*$")if #k>=2 and k~=v then map[k]=v end
end
if next(map)==nil then return rawText end
local out={}local lead=rawText:match("^(%s*)") or ""for tok,sep in rawText:gmatch("(%S+)(%s*)") do
local pre,core,post=tok:match("^([%p%(%)]*)(.-)([%p%(%)]*)$")if core and map[core] then out[#out+1]=(pre or "")..map[core]..(post or "") else out[#out+1]=tok end
out[#out+1]=sep
end
if #out==0 then return rawText end
return lead..table.concat(out)end
local function tokensOf(s)local t={}for w in tostring(s):gmatch("%S+") do
local core=w:match("^[%p]*(.-)[%p]*$") or w
core=core:gsub("^\224\165\164",""):gsub("^\224\165\165",""):gsub("\224\165\164$",""):gsub("\224\165\165$","")if #core>0 then t[#t+1]=core end
end
return t
end
local function lev(a,b)if a==b then return 0 end
local la,lb=#a,#b
if la==0 then return lb end
if lb==0 then return la end
if la>60 or lb>60 then return math.max(la,lb) end
local prev={}for j=0,lb do prev[j]=j end
for i=1,la do
local cur={}cur[0]=i
for j=1,lb do
local cost=1
if a:byte(i)==b:byte(j) then cost=0 end
local v=prev[j]+1
if cur[j-1]+1<v then v=cur[j-1]+1 end
if prev[j-1]+cost<v then v=prev[j-1]+cost end
cur[j]=v
end
prev=cur
end
return prev[lb]end
local function sameWords(said,got)local a=tokensOf(said)local b=tokensOf(got)if #b==#a+1 and config.emoji then
local c=b[#b]:byte(1)if c and c>=240 and c<=244 then table.remove(b) end
end
if #a~=#b then return false end
for i=1,#a do
local x,y=a[i],b[i]if x~=y then
if(config.polish or 0)>=2 then return false end
if knownW[x] or math.abs(charLen(x)-charLen(y))>1 then return false end
if knownW[y] then
elseif(config.polish or 0)==0 and scriptOf(x)==0 and #x>=4 and x:sub(1,1)==y:sub(1,1) and math.abs(#x-#y)<=1 and lev(x,y)<=2 then
else return false end
end
end
return true
end
function processOffline(rawText,callback)if config.use_sound then service.speak("Processing Offline") end
callback(applyDictionary(rawText))end
local hinglishWords="hai|hain|nahi|nahin|kya|aap|tum|mera|meri|kal|milte|kar|rahe|raha|hoon|hun|bhai|theek|thik|accha|acha|kuch|bohot|bahut|yaar|kaise|abhi|baad|phir|bhi|toh|kyun|matlab"function replyLang(text)local t=tostring(text or "")if t:find("[\224-\239]") then return "Hindi in Devanagari script" end
local low=" "..t:lower():gsub("[%p]"," ").." "for w in hinglishWords:gmatch("[^|]+") do
if low:find(" "..w.." ") then return "Hinglish, Hindi words written in Latin letters" end
end
if t:find("%a") then return "English" end
return config.source_lang
end
function parseReplies(raw,incoming,prompt)local out={}local t=tostring(raw or ""):gsub("^%s*(.-)%s*$","%1"):gsub("(%s)([A-Ca-c1-3])[%)%.%-:]%s","\n%2) ")if not t:find("\n") then t=t:gsub("|","\n") end
local inc=tostring(incoming or ""):lower():gsub("%s+","")local plow=prompt and prompt:lower() or ""local seen=0
for line in(t.."\n"):gmatch("(.-)\n") do
local q=line:gsub("^%s*[A-Ca-c1-3][%)%.%-:]%s*",""):gsub("^%s*(.-)%s*$","%1")local low=q:lower()seen=seen+1
local good=#q>=2 and #q<=300 and(q:find("[%a%d]") or q:find("[\194-\244]")) and low:gsub("%s+","")~=inc
if good and #q>11 and plow:find(low:sub(1,12),1,true) then good=false end
if good then out[#out+1]=q; if #out==3 then break end end
end
return out,seen
end
function processWithAI(rawText,isSmartReplyMode,callback,retryMode)local txtProcessed=applyDictionary(rawText)if not isSmartReplyMode then
if not config.ai_correct and not config.trans then callback(txtProcessed); return end
if not config.trans and not txtProcessed:find("%s") and #txtProcessed<=24 then callback(txtProcessed); return end
end
local text_ai=config.ai_model
if text_ai=="Deepgram (Fast Audio)" then
if config.groq_api_key~="" then text_ai="Groq AI (Free Key)" else text_ai="Free AI (No Key Needed)" end
end
local cleanPrompt=txtProcessed:gsub("\\","\\\\"):gsub('"','\\"'):gsub("\n"," "):gsub("\r","")local baseSysPrompt
if config.trans then
baseSysPrompt="Translate the text into "..config.target_lang..". Output only the translation."else
baseSysPrompt="Fix spelling, grammar and spacing only. Keep every word, same order, same language. Never add, remove, replace or reorder. Never answer. Output only the fixed text."end
local sysPrompt=baseSysPrompt..(config.auto_punct and " Add correct punctuation." or " Do not add punctuation.")..(config.emoji and " Put suitable emojis at the end." or " Do not add emojis.").." No tags, no markdown.".."\nRules: "..config.t_learning:gsub("|"," ")local userPrompt
if isSmartReplyMode then
local chatContext=getChatScreenContext()local sample=cleanPrompt
if sample=="" then sample=chatContext end
userPrompt="Write three short replies to the last message: positive, negative, funny. One per line, no labels. Each must answer that message directly, stay under 15 words, and never ask about unrelated details or codes. Answer only in "..replyLang(sample)..", the same language and script as the message, even if these instructions are in English. Message: "..sample
if retryMode then userPrompt="No labels, three lines only. "..userPrompt end
else
userPrompt="Style: "..getAppProfile()..". Language: "..(config.trans and("translate to "..config.target_lang) or("keep "..config.source_lang))..". Text: "..cleanPrompt
end
local function sayWhy(code)local c=tostring(code or "")if c:find("NOKEY") then return "No API key is saved."elseif c:find("401") or c:find("403") then return "The API key was refused."elseif c:find("429") then return "The AI is busy or out of free quota."elseif c:find("NET") or c=="CRASH" then return "No internet."else return "The AI did not answer." end
end
local function finish(res,used)local r=tostring(res or "")if used=="-" then config.groq_model=""; pcall(saveConfig)elseif used and used~="" and used~=config.groq_model then config.groq_model=used; pcall(saveConfig) end
local failed=(r=="" or r:sub(1,5)=="ERROR" or r=="CRASH")if isSmartReplyMode then
local opts,seen={},0
if not failed and #r>1 then opts,seen=parseReplies(r,txtProcessed,userPrompt) end
if #opts>=3 then callback(opts); return end
if not retryMode then processWithAI(rawText,true,callback,true); return end
showError("Replies failed","No replies were usable. "..#opts.." of "..seen.." lines were usable.\n\nModel answer:\n"..r:sub(1,800),"No replies. Details on screen.")return
end
if config.trans then
if failed then if #r>12 then showError("Translation failed",sayWhy(r).."\n\nModel answer:\n"..r:sub(1,800),"Translation failed. Nothing typed.") else service.speak("Translation failed. "..sayWhy(r).." Nothing typed. Words stay in the box.") end
elseif r==txtProcessed then
if config.target_lang==config.source_lang then callback(r) else service.speak("Translation failed. Your words were typed.") end
else callback(r) end
return
end
if failed then callback(txtProcessed); if #r>12 then showError("AI failed",sayWhy(r).."\n\nModel answer:\n"..r:sub(1,800),"Typed exactly as you said. "..sayWhy(r)) else service.speak("Typed exactly as you said. "..sayWhy(r)) end
elseif sameWords(txtProcessed,r) and not(txtProcessed:find("\n") and not r:find("\n")) then callback(r)else callback(txtProcessed); service.speak("Typed your exact words.") end
end
if config.use_sound then service.speak("Processing...") end
if text_ai=="Groq AI (Free Key)" and config.groq_api_key=="" then finish("ERROR_NOKEY"); return end
if text_ai=="Free AI (No Key Needed)" then
task(function(req_prompt)local s,res=pcall(function()require "import"; import "java.net.URL"; import "java.net.URLEncoder"; import "java.io.BufferedReader"; import "java.io.InputStreamReader"local url=URL("https://text.pollinations.ai/prompt/"..URLEncoder.encode(req_prompt,"UTF-8"))local conn=url.openConnection(); conn.setRequestMethod("GET"); conn.setRequestProperty("User-Agent","Mozilla/5.0")conn.setConnectTimeout(30000); conn.setReadTimeout(90000)if conn.getResponseCode()~=200 then return "ERROR" end
local reader=BufferedReader(InputStreamReader(conn.getInputStream(),"UTF-8")); local result=""; local line=reader.readLine()while line do result=result..line; line=reader.readLine() end; reader.close()return result:gsub(" thinking.-</think>",""):gsub("^%s*(.-)%s*$","%1")end)if s then return res else return "CRASH" end
end,sysPrompt.." "..userPrompt,function(res) finish(res) end)elseif text_ai=="Groq AI (Free Key)" then
local safeSys=sysPrompt:gsub("\\","\\\\"):gsub('"','\\"'):gsub("\n","\\n")local safeUser=userPrompt:gsub("\\","\\\\"):gsub('"','\\"'):gsub("\n","\\n")task(function(key,sys,usr,cached,prefs,ask,pick)local ids={}local mc,me,mb=ask("https://api.groq.com/openai/v1/models","Authorization","Bearer "..key,nil,true)if mc==200 and mb then for id in tostring(mb):gmatch('"id"%s*:%s*"([^"]+)"') do ids[#ids+1]=id end end
local cands={}local function add(x)if not x or x=="" then return end
for j=1,#cands do if cands[j]==x then return end end
cands[#cands+1]=x
end
add(cached)for i=1,#prefs do add(prefs[i]) end
add(pick(ids,"",prefs))for i=1,#ids do add(ids[i]) end
local tried={}local last="ERROR_NOMODEL"local cachedBad=false
for i=1,#cands do
if i>4 then break end
local mdl=cands[i]local s,res=pcall(function()require "import"; import "java.net.URL"; import "java.io.OutputStreamWriter"; import "java.io.BufferedReader"; import "java.io.InputStreamReader"local body='{"model": "'..mdl..'", "temperature": 0.2, "max_tokens": 700, "messages": [{"role": "system", "content": "'..sys..'"}, {"role": "user", "content": "'..usr..'"}]}'local conn=URL("https://api.groq.com/openai/v1/chat/completions").openConnection()conn.setRequestMethod("POST"); conn.setRequestProperty("Authorization","Bearer "..key)conn.setRequestProperty("Content-Type","application/json"); conn.setDoOutput(true)conn.setConnectTimeout(20000); conn.setReadTimeout(60000)local out=OutputStreamWriter(conn.getOutputStream(),"UTF-8"); out.write(body); out.flush(); out.close()local code=conn.getResponseCode()if code~=200 then local eb=""; pcall(function() local st=conn.getErrorStream(); if st then local rd=BufferedReader(InputStreamReader(st,"UTF-8")); local l=rd.readLine(); while l do eb=eb..l; l=rd.readLine() end; rd.close() end end); return "ERROR_"..code.." "..eb:sub(1,300) end
local reader=BufferedReader(InputStreamReader(conn.getInputStream(),"UTF-8")); local result=""; local line=reader.readLine()while line do result=result..line; line=reader.readLine() end; reader.close()local parsed=nil; local sj,j=pcall(require,"cjson")if sj and j then local d=j.decode(result); if d and d.choices and d.choices[1] then parsed=d.choices[1].message.content end end
local finalRes=parsed or(result:match('"content"%s*:%s*"(.-)"') or "")finalRes=finalRes:gsub(" thinking.-</think>",""):gsub('\\n','\n'):gsub('\\"','"'):gsub('\\\\','\\'):gsub("^%s*(.-)%s*$","%1")if finalRes=="" then return "ERROR_EMPTY "..result:sub(1,300) end
return finalRes
end)if s and res and res:sub(1,5)~="ERROR" then return res,mdl end
last=(s and res) or "ERROR_NET"tried[#tried+1]=mdl.." "..tostring(last):sub(1,60)if mdl==cached and tostring(last):find("404") then cachedBad=true end
end
return last.."\nTried: "..table.concat(tried," | ").."\nModels list HTTP: "..tostring(mc),(cachedBad and "-" or "")end,config.groq_api_key,safeSys,safeUser,config.groq_model,groqPrefs,keyAsk,pickModel,function(res,used) finish(res,used) end)end
end
function processAudioWithAI(audioFilePath,callback)if config.ai_model=="Free AI (No Key Needed)" then service.speak("Select API Key model for audio.") callback(""); return end
local langCode=languageMap[config.source_lang] or "en"if config.ai_model=="Deepgram (Fast Audio)" then
if config.dg_api_key=="" then service.speak("Deepgram Key missing."); callback(""); return end
task(function(key,path,langStr)local s,res=pcall(function()require "import"; import "java.io.File"; import "java.io.FileInputStream"; import "java.net.URL"local file=File(path)if not file.exists() then return "ERROR" end
local url=URL("https://api.deepgram.com/v1/listen?model=nova-2&language="..langStr.."&smart_format=true")local conn=url.openConnection(); conn.setRequestMethod("POST"); conn.setRequestProperty("Authorization","Token "..key); conn.setRequestProperty("Content-Type","audio/m4a"); conn.setDoOutput(true)conn.setConnectTimeout(30000); conn.setReadTimeout(90000)local out=conn.getOutputStream(); local fis=FileInputStream(file); local buffer=luajava.bindClass("java.lang.reflect.Array").newInstance(luajava.bindClass("byte"),4096)local bytesRead=fis.read(buffer)while bytesRead~=-1 do out.write(buffer,0,bytesRead); bytesRead=fis.read(buffer) end
fis.close(); out.flush(); out.close(); file.delete()local reader=luajava.newInstance("java.io.BufferedReader",luajava.newInstance("java.io.InputStreamReader",conn.getInputStream(),"UTF-8"))local result=""; local line=reader.readLine()while line do result=result..line; line=reader.readLine() end; reader.close()return result:match('"transcript"%s*:%s*"(.-)"'):gsub('\\"','"'):gsub('\\\\','\\')end)if s then return res else return "ERROR" end
end,config.dg_api_key,audioFilePath,langCode,function(res) if res=="ERROR" then callback("") else callback(res) end end)else
service.speak("Deepgram is the audio engine.") callback("")end
end
function triggerAutoSend()local root=nil
pcall(function() root=service.getRootInActiveWindow() end)if not root then return end
task(800,function() pcall(function()local function clickSend(node,d)if not node or(d or 0)>30 then return false end
local txt=(tostring(node.getContentDescription() or "")..tostring(node.getText() or "")..tostring(node.getViewIdResourceName() or "")):lower()if txt:find("send") or txt:find("भेजें") or txt:find("enviar") or txt:find("envoyer") then
if node.isClickable() then node.performAction(AccessibilityNodeInfo.ACTION_CLICK); return true
elseif node.getParent() and node.getParent().isClickable() then node.getParent().performAction(AccessibilityNodeInfo.ACTION_CLICK); return true end
end
for i=0,node.getChildCount()-1 do if clickSend(node.getChild(i),(d or 0)+1) then return true end end; return false
end; clickSend(root,0)end) end)end
local function nodeClass(n)local ok,c=pcall(function() return tostring(n.getClassName() or "") end)if ok then return c end
return ""end
local function ownPackage()local ok,p=pcall(function() return tostring(service.getPackageName() or "") end)if ok then return p end
return ""end
local function isOwnNode(n,allowOwn)if allowOwn then return false end
local ok,p=pcall(function() return tostring(n.getPackageName() or "") end)if not ok or p=="" then return false end
local me=ownPackage()return me~="" and p==me
end
local function looksEditable(n)local ok,e=pcall(function() return n.isEditable() end)if ok and e then return true end
local c=nodeClass(n)return c:find("EditText")~=nil or c:find("AutoCompleteTextView")~=nil or c:find("SearchView")~=nil
end
local function looksWeb(n)local c=nodeClass(n)return c:find("WebView")~=nil or c:find("Editor")~=nil
end
local function findField(root,allowOwn)if not root then return nil end
local function focused(mode)local ok,n=pcall(function() return root.findFocus(mode) end)if ok and n and not isOwnNode(n,allowOwn) and looksEditable(n) then return n end
return nil
end
local n=focused(AccessibilityNodeInfo.FOCUS_INPUT)if n then return n end
n=focused(AccessibilityNodeInfo.FOCUS_ACCESSIBILITY)if n then return n end
local best=nil
local web=nil
local visited=0
local function walk(node,depth)if not node or depth>40 or visited>2500 then return end
visited=visited+1
if not isOwnNode(node,allowOwn) then
if not best and looksEditable(node) then best=node end
if not web and looksWeb(node) then web=node end
end
local cnt=0
pcall(function() cnt=node.getChildCount() end)for i=0,cnt-1 do walk(node.getChild(i),depth+1) end
end
walk(root,0)return best or web
end
function getTargetNode(allowOwn)local ok,root=pcall(function() return service.getRootInActiveWindow() end)local n=nil
if ok then n=findField(root,allowOwn) end
if n then return n end
local wins=nil
pcall(function() wins=service.getWindows() end)if wins then
local cnt=0
pcall(function() cnt=wins.size() end)for i=0,cnt-1 do
local w=wins.get(i)local r=nil
pcall(function() r=w.getRoot() end)local f=findField(r,allowOwn)if f then return f end
end
end
return nil
end
local function hintText(n)local ok,h=pcall(function() return tostring(n.getHintText() or "") end)if ok then return h end
return ""end
local function existingText(n)local ok,t=pcall(function() return tostring(n.getText() or "") end)if not ok or t=="" then return "" end
local flat=t:lower():gsub("%s+","")if flat=="message" or flat=="typeamessage" or flat=="मैसेज" or flat=="संदेश" or flat=="reply" or flat=="search" or flat=="खोजें" then return "" end
if hintText(n)==t then return "" end
return t
end
local function joinText(cur,add)if cur=="" or cur:match("^%s*$") then return add end
if config.auto_newline then return cur.."\n"..add end
return cur.." "..add
end
local function setFieldText(n,txt)pcall(function() n.performAction(AccessibilityNodeInfo.ACTION_FOCUS) end)local ok=false
pcall(function()local args=Bundle()args.putCharSequence(AccessibilityNodeInfo.ACTION_ARGUMENT_SET_TEXT_CHARSEQUENCE,txt)ok=n.performAction(AccessibilityNodeInfo.ACTION_SET_TEXT,args)end)if not ok then pcall(function() ok=service.setText(n,txt) end) end
if ok then
pcall(function()local a=Bundle()a.putInt(AccessibilityNodeInfo.ACTION_ARGUMENT_SELECTION_START_INT,#txt)a.putInt(AccessibilityNodeInfo.ACTION_ARGUMENT_SELECTION_END_INT,#txt)n.performAction(AccessibilityNodeInfo.ACTION_SET_SELECTION,a)end)return true
end
return false
end
local function pasteFieldText(n,txt)local ok=false
if config.auto_newline then txt=txt.."\n" end
pcall(function() service.copy(txt) end)pcall(function() n.performAction(AccessibilityNodeInfo.ACTION_FOCUS) end)pcall(function() ok=n.performAction(AccessibilityNodeInfo.ACTION_PASTE) end)if ok then return true end
pcall(function() n.performAction(AccessibilityNodeInfo.ACTION_CLICK) end)pcall(function() ok=n.performAction(AccessibilityNodeInfo.ACTION_PASTE) end)return ok
end
local function injectInto(n,txt)if not n then return false end
if setFieldText(n,joinText(existingText(n),txt)) then return true end
pcall(function() n.performAction(AccessibilityNodeInfo.ACTION_CLICK) end)if setFieldText(n,joinText(existingText(n),txt)) then return true end
if pasteFieldText(n,txt) then return true end
return false
end
function pasteToNode(finalTxt)if not finalTxt or not tostring(finalTxt):match("%S") then service.speak("Nothing to type."); return end
local txt=finalTxt
if _G.AIVoiceTypeDlg and _G.AIVoiceTypeDlg.isShowing() then pcall(function() _G.AIVoiceTypeDlg.dismiss() end) end
local done=false
local function attempt()if done then return end
if injectInto(getTargetNode(false),txt) then done=true end
if not done and injectInto(_G.targetNode,txt) then done=true end
if done then
triggerFeedback("success")if config.auto_send then triggerAutoSend() end
_G.targetNode=nil
end
end
task(300,attempt)task(800,attempt)task(1400,attempt)task(2200,function()if done then return end
attempt()if not done then
pcall(function() service.copy(txt) end)triggerFeedback("success")local se=showError
if type(se)=="function" then se("Insert failed","The text could not be inserted into the app. It has been copied to the clipboard, so you can paste it yourself.","Insert failed, copied instead.") else pcall(function() service.speak("Insert failed, copied instead.") end) end
_G.targetNode=nil
end
end)end
function openLanguageSelector(isSource,btnToUpdate)local searchLayout={LinearLayout,orientation="vertical",{EditText,id="edt_search",hint="Search Language...",singleLine=true},{ListView,id="list_langs",layout_weight=1}}local langDlg=LuaDialog(service); langDlg.setTitle(isSource and "Select Source Language" or "Select Target Language"); langDlg.setView(loadlayout(searchLayout))local adp=ArrayAdapter(service,android.R.layout.simple_list_item_1,langList); list_langs.setAdapter(adp)edt_search.addTextChangedListener(luajava.createProxy("android.text.TextWatcher",{beforeTextChanged=function() end,onTextChanged=function(s) adp.getFilter().filter(s) end,afterTextChanged=function() end}))list_langs.setOnItemClickListener(luajava.createProxy("android.widget.AdapterView$OnItemClickListener",{onItemClick=function(adapter,view) local selectedLang=tostring(view.getText()); btnToUpdate.setText(selectedLang); if isSource then config.source_lang=selectedLang else config.target_lang=selectedLang end; saveConfig(); langDlg.dismiss() end})); langDlg.show()end
function sttTag()return prefs.getString("stt_locale","")end
function openLocaleSelector(btn)local labels={}pcall(function()import "java.util.Locale"local ls=Locale.getAvailableLocales()for i=0,#ls-1 do
local l=ls[i]local t=tostring(l.toString())if #t>1 then
local nm=tostring(l.getDisplayName())if nm=="null" or nm=="" then nm=t end
labels[#labels+1]=nm.." - "..t
end
end
end)if #labels==0 then labels={"Hindi - hi-IN","English (India) - en-IN"} end
table.sort(labels)local lay={LinearLayout,orientation="vertical",{TextView,text="Speech language: pick a name or tag"},{EditText,id="edt_loc",text=speechTag(config.source_lang),singleLine=true},{Button,id="btn_loc_save",text="USE THIS TAG"},{EditText,id="edt_lsearch",hint="Search name or tag...",singleLine=true},{ListView,id="list_loc",layout_weight=1}}local dlg=LuaDialog(service); dlg.setView(loadlayout(lay))local adp=ArrayAdapter(service,android.R.layout.simple_list_item_1,labels); list_loc.setAdapter(adp)edt_lsearch.addTextChangedListener(luajava.createProxy("android.text.TextWatcher",{beforeTextChanged=function() end,onTextChanged=function(s) adp.getFilter().filter(s) end,afterTextChanged=function() end}))local function use(t,label)local nm=label and label:match("^(.-) %- ")if not nm then
for i=1,#labels do
local l=labels[i]if l:sub(-#t-3)==" - "..t then nm=l:sub(1,#l-#t-3); break end
end
end
pcall(function() prefs.edit().putString("stt_locale",t).commit() end)local base=t:match("^(%a+)")for n,c in pairs(languageMap) do
if c==base then config.source_lang=n; saveConfig(); break end
end
if btn then btn.setText(label or(nm and(nm.." - "..t) or t)) end
service.speak("Speech language set to "..(nm and(nm..", "..t) or t))pcall(function() dlg.dismiss() end)end
btn_loc_save.onClick=function()local t=tostring(edt_loc.getText() or ""):match("^%s*(.-)%s*$")if t~="" then use(t) end
end
list_loc.setOnItemClickListener(luajava.createProxy("android.widget.AdapterView$OnItemClickListener",{onItemClick=function(a,v) local s=tostring(v.getText()); use(s:match(" - ([%w%-]+)$") or s,s) end}))dlg.show()end
function openModelSettings()local layout={LinearLayout,orientation="vertical",{TextView,text="Model Settings"},{TextView,text="Primary Language (Source):"},{Button,id="btn_source",text=config.source_lang},{TextView,text="Target Language (Translation):"},{Button,id="btn_target",text=config.target_lang},{TextView,text="Speech Recognition Locale:"},{Button,id="btn_locale",text=speechTag(config.source_lang)},{TextView,text="AI Model:"},{Spinner,id="spn_model"},{TextView,text="Output Style:"},{Spinner,id="spn_style"},{Button,id="btn_close_model",text="CLOSE"}}local mDlg=LuaDialog(service); mDlg.setView(loadlayout(layout)); local window=mDlg.getWindow(); pcall(flags,window)btn_source.onClick=function(v) openLanguageSelector(true,btn_source) end
btn_locale.onClick=function(v) openLocaleSelector(btn_locale) end
btn_target.onClick=function(v) openLanguageSelector(false,btn_target) end
local styleList={"Default (Smart Auto-Correct)","Friendly & Casual","Professional & Formal","Universal Clear Language","Group Chat Mode","Insult & Roast Mode"}local adpStyle=ArrayAdapter(service,android.R.layout.simple_spinner_dropdown_item,styleList); spn_style.setAdapter(adpStyle); for i=1,#styleList do if styleList[i]==config.text_style then spn_style.setSelection(i-1) end end
local modelList={"Free AI (No Key Needed)","Groq AI (Free Key)","Deepgram (Fast Audio)"}local adpModel=ArrayAdapter(service,android.R.layout.simple_spinner_dropdown_item,modelList); spn_model.setAdapter(adpModel); for i=1,#modelList do if modelList[i]==config.ai_model then spn_model.setSelection(i-1) end end
btn_close_model.onClick=function(v)config.ai_model=tostring(spn_model.getSelectedItem()); config.text_style=tostring(spn_style.getSelectedItem())saveConfig(); mDlg.dismiss()end; mDlg.show()end
local function textOf(w)local t=""pcall(function() t=tostring(w.getText() or "") end)if t=="nil" or t=="null" then t="" end
return t
end
local function fieldText(w)return(textOf(w):gsub("%s+",""))end
function keyAsk(url,header,value,body,raw)local s,code,txt=pcall(function()require "import"; import "java.net.URL"; import "java.io.OutputStreamWriter"; import "java.io.BufferedReader"; import "java.io.InputStreamReader"local conn=URL(url).openConnection()conn.setRequestProperty(header,value)if body then
conn.setRequestMethod("POST"); conn.setRequestProperty("Content-Type","application/json"); conn.setDoOutput(true)local out=OutputStreamWriter(conn.getOutputStream(),"UTF-8"); out.write(body); out.flush(); out.close()else conn.setRequestMethod("GET") end
conn.setConnectTimeout(30000); conn.setReadTimeout(60000)local c=conn.getResponseCode()local r=""local st=nil
if c==200 then st=conn.getInputStream() else st=conn.getErrorStream() end
if st then
local rd=BufferedReader(InputStreamReader(st,"UTF-8"))local l=rd.readLine()while l do r=r..l; l=rd.readLine() end
rd.close()end
return c,r
end)if not s then return -1,"read error: "..(function(e) local s=tostring(e or ""); pcall(function() if e and e.getMessage then s=tostring(e.getMessage() or s) end end); return(s:gsub("^[^:]*:%d+: ","")) end)(code),"" end
local bd=tostring(txt or "")if not raw then bd=bd:sub(1,300) end
return tonumber(code) or -1,nil,bd
end
function keyVerdict(name,c,err)if c==200 then return name.." works." end
if c==401 or c==403 then return name.." is wrong." end
if c==429 then return name.." not checked, busy." end
if c>=500 then return name.." not checked, server problem." end
if c>0 then return name.." not checked, answer "..c.."." end
if err then return name.." not checked: "..err end
return name.." not checked, no connection."end
function openApiSettings()local layout={LinearLayout,orientation="vertical",{ScrollView,layout_weight=1,{LinearLayout,orientation="vertical",{TextView,text="API Keys Settings"},{TextView,text="Groq API Key (text and translation):"},{EditText,id="edt_groqkey",text=config.groq_api_key,singleLine=true},{TextView,text="Deepgram API Key (audio only):"},{EditText,id="edt_dgkey",text=config.dg_api_key,singleLine=true},{Button,id="btn_check_keys",text="CHECK MY KEYS"},{LinearLayout,orientation="horizontal",{Button,id="btn_save_keys",text="SAVE",layout_weight=1},{Button,id="btn_cancel_keys",text="CANCEL",layout_weight=1}}}}}local apiDlg=LuaDialog(service); apiDlg.setView(loadlayout(layout)); local window=apiDlg.getWindow(); pcall(flags,window)btn_save_keys.onClick=function(v)config.groq_api_key=fieldText(edt_groqkey)config.dg_api_key=fieldText(edt_dgkey)saveConfig()local g=prefs.getString("groq_api_key","")local d=prefs.getString("dg_api_key","")if g==config.groq_api_key and d==config.dg_api_key then
service.speak("Saved. Groq key "..(g=="" and "is empty" or("saved, "..#g.." characters"))..". Deepgram key "..(d=="" and "is empty" or("saved, "..#d.." characters"))..".")apiDlg.dismiss()else
service.speak("Save failed, key not written.")end
end
btn_check_keys.onClick=function(v)local g=fieldText(edt_groqkey)local d=fieldText(edt_dgkey)service.speak("Checking keys.")task(function(gk,dk,ask,verdict,prefs,pick,cached)local ok,short,full=pcall(function()local sa,fa="No Groq key.","No Groq key."if gk~="" then
local mc,me,mb=ask("https://api.groq.com/openai/v1/models","Authorization","Bearer "..gk,nil,true)local ids={}if mc==200 and mb then for id in tostring(mb):gmatch('"id"%s*:%s*"([^"]+)"') do ids[#ids+1]=id end end
local cands={}local function add(x)if not x or x=="" then return end
for j=1,#cands do if cands[j]==x then return end end
cands[#cands+1]=x
end
add(cached)for i=1,#prefs do add(prefs[i]) end
add(pick(ids,"",prefs))for i=1,#ids do add(ids[i]) end
local lines={}local verdictDone=false
local anyCode=false
for i=1,#cands do
if i>5 then break end
local mdl=cands[i]local c,e,b=ask("https://api.groq.com/openai/v1/chat/completions","Authorization","Bearer "..gk,'{"model": "'..mdl..'", "max_tokens": 1, "messages": [{"role": "user", "content": "hi"}]}')lines[#lines+1]=mdl.." -> "..tostring(c)if c and c>0 then anyCode=true end
if c==200 then sa="Groq key works. Model "..mdl.." works."; verdictDone=true; break
elseif c==401 or c==403 then sa="Groq key is wrong."; verdictDone=true; break
elseif c==429 then sa="Groq key works, but the model is busy. Try later."; verdictDone=true; break end
end
if not verdictDone then
if anyCode then sa="Groq key works, but no model could be used." else sa="Groq key not checked, no connection." end
end
fa=sa.."\nModels: "..table.concat(lines,", ").."\nModels list HTTP: "..tostring(mc).."\nBody: "..tostring(mb or ""):sub(1,300)end
local sb,fb="No Deepgram key.","No Deepgram key."if dk~="" then
local c,e,b=ask("https://api.deepgram.com/v1/projects","Authorization","Token "..dk)sb=verdict("Deepgram key",c)fb=verdict("Deepgram key",c,e).."\nHTTP: "..tostring(c).."\nBody: "..tostring(b or "")end
return sa.." "..sb,fa.."\n\n"..fb
end)return ok,short,full
end,g,d,keyAsk,keyVerdict,groqPrefs,pickModel,config.groq_model,function(ok,short,full)local show=showError
if not ok or type(short)~="string" then short="Could not check the keys: "..(function(e) local s=tostring(e or ""); pcall(function() if e and e.getMessage then s=tostring(e.getMessage() or s) end end); return(s:gsub("^[^:]*:%d+: ","")) end)(short) end
if type(full)~="string" then full=short end
if short:find("not checked") or short:find("is wrong") or short:find("Could not") or short:find("not available") or short:find("no model could be used") then
if type(show)=="function" then show("Key check",full,short) else pcall(function() service.speak(short) end) end
else
pcall(function() service.speak(short) end)end
end)end
btn_cancel_keys.onClick=function(v) apiDlg.dismiss() end; apiDlg.show()end
function openButtonSettings()local layout={LinearLayout,orientation="vertical",{ScrollView,layout_weight=1,{LinearLayout,orientation="vertical",{TextView,text="More Settings"},{Switch,id="sw_sound",text="Sound Feedback"},{Switch,id="sw_vibrate",text="Vibration Feedback"},{Switch,id="sw_autopunct",text="Auto Punctuation"},{Switch,id="sw_autonewline",text="Auto New Line"},{Switch,id="sw_autosend",text="Auto-Send Message"},{Switch,id="sw_smartreply",text="Smart Context Auto-Reply"},{Switch,id="sw_aicorrect",text="AI Correction (off = type exactly)"},{Switch,id="sw_cont",text="Continuous Listening"},{Button,id="btn_cmds",text="Voice Commands"},{Switch,id="sw_appprofile",text="Auto App-Specific Style"},{Switch,id="sw_offline",text="Offline Mode"},{Switch,id="sw_trans",text="Translation Mode"},{Switch,id="sw_emoji",text="Auto Emoji"},{Button,id="btn_close_btnset",text="CLOSE"}}}}local bDlg=LuaDialog(service); bDlg.setView(loadlayout(layout)); local window=bDlg.getWindow(); pcall(flags,window)sw_sound.setChecked(config.use_sound==true); sw_vibrate.setChecked(config.use_vibrate==true)sw_autopunct.setChecked(config.auto_punct==true); sw_autonewline.setChecked(config.auto_newline==true)sw_autosend.setChecked(config.auto_send==true); sw_smartreply.setChecked(config.smart_reply==true); sw_appprofile.setChecked(config.app_profile==true)sw_aicorrect.setChecked(config.ai_correct==true); sw_cont.setChecked(config.cont==true)sw_offline.setChecked(config.offline==true); sw_trans.setChecked(config.trans==true); sw_emoji.setChecked(config.emoji==true)btn_cmds.onClick=function(v) openCmdSettings() end
btn_close_btnset.onClick=function(v)config.use_sound=sw_sound.isChecked(); config.use_vibrate=sw_vibrate.isChecked()config.auto_punct=sw_autopunct.isChecked(); config.auto_newline=sw_autonewline.isChecked()config.auto_send=sw_autosend.isChecked(); config.smart_reply=sw_smartreply.isChecked(); config.app_profile=sw_appprofile.isChecked()config.ai_correct=sw_aicorrect.isChecked(); config.cont=sw_cont.isChecked()config.offline=sw_offline.isChecked(); config.trans=sw_trans.isChecked(); config.emoji=sw_emoji.isChecked()saveConfig(); bDlg.dismiss()end; bDlg.show()end
local function confirmDelete(title,msg,onYes)local b=AlertDialog.Builder(service)b.setTitle(title)b.setMessage(msg)b.setPositiveButton("YES",{onClick=function() onYes() end})b.setNegativeButton("NO",nil)local d=b.create()pcall(function() d.getWindow().setType(2032) end)d.show()end
function openTLearningManager()local rulesTable={}for rule in config.t_learning:gmatch("[^|]+") do
if rule:match("%S") then table.insert(rulesTable,rule) end
end
local layout={LinearLayout,orientation="vertical",{TextView,text="AI Training (T-Learning)"},{TextView,text="Enter New Rule:"},{EditText,id="edt_new_rule",hint="Example: fix grammar only.",minLines=2},{Button,id="btn_add_rule",text="ADD RULE"},{TextView,text="Saved Rules (Tap to delete):"},{ListView,id="list_rules",layout_height="150dp",background="#f0f0f0"},{LinearLayout,orientation="horizontal",{Button,id="btn_save_tlearn",text="SAVE & CLOSE",layout_weight=1},{Button,id="btn_clear_rules",text="CLEAR ALL",layout_weight=1}}}local tDlg=LuaDialog(service); tDlg.setView(loadlayout(layout)); local window=tDlg.getWindow(); pcall(flags,window)local adpRules=ArrayAdapter(service,android.R.layout.simple_list_item_1,rulesTable)list_rules.setAdapter(adpRules)btn_add_rule.onClick=function(v)local newRule=textOf(edt_new_rule)if newRule:match("%S") then adpRules.add(newRule); edt_new_rule.setText(""); service.speak("Rule Added") end
end
list_rules.setOnItemClickListener(luajava.createProxy("android.widget.AdapterView$OnItemClickListener",{onItemClick=function(adapter,view,position,id)local ruleText=adpRules.getItem(position)confirmDelete("Delete Rule?",'Delete this rule:\n\n"'..ruleText..'"?',function() adpRules.remove(ruleText); service.speak("Rule Deleted") end)end
}))btn_clear_rules.onClick=function(v) adpRules.clear(); service.speak("All Rules Cleared") end
btn_save_tlearn.onClick=function(v)local finalRules=""for i=0,adpRules.getCount()-1 do if finalRules=="" then finalRules=adpRules.getItem(i) else finalRules=finalRules.."|"..adpRules.getItem(i) end end
config.t_learning=finalRules; saveConfig(); service.speak("Rules Saved"); tDlg.dismiss()end; tDlg.show()end
function openDictionaryManager()local dictTable={}for entry in config.user_dict:gmatch("[^|]+") do if entry:match("%S") then table.insert(dictTable,entry) end end
local layout={LinearLayout,orientation="vertical",{TextView,text="My Dictionary"},{LinearLayout,orientation="horizontal",{EditText,id="edt_wrong",hint="Wrong Word",layout_weight=1},{EditText,id="edt_right",hint="Correct Word",layout_weight=1}},{Button,id="btn_add_dict",text="ADD WORD"},{TextView,text="Saved words:"},{ListView,id="list_dict",layout_height="150dp",background="#f0f0f0"},{LinearLayout,orientation="horizontal",{Button,id="btn_save_dict",text="SAVE & CLOSE",layout_weight=1},{Button,id="btn_clear_dict",text="CLEAR ALL",layout_weight=1}}}local dictDlg=LuaDialog(service); dictDlg.setView(loadlayout(layout)); local window=dictDlg.getWindow(); pcall(flags,window)local adpDict=ArrayAdapter(service,android.R.layout.simple_list_item_1,dictTable)list_dict.setAdapter(adpDict)btn_add_dict.onClick=function(v)local w=textOf(edt_wrong); local r=textOf(edt_right)if w:match("%S") and r:match("%S") then adpDict.add(w.."="..r); edt_wrong.setText(""); edt_right.setText(""); service.speak("Word Added") end
end
list_dict.setOnItemClickListener(luajava.createProxy("android.widget.AdapterView$OnItemClickListener",{onItemClick=function(adapter,view,position,id)local dictEntry=adpDict.getItem(position)confirmDelete("Delete Word?",'Delete this word:\n\n"'..dictEntry..'"?',function() adpDict.remove(dictEntry); service.speak("Word Deleted") end)end
}))btn_clear_dict.onClick=function(v) adpDict.clear(); service.speak("All Words Cleared") end
btn_save_dict.onClick=function(v)local finalDict=""for i=0,adpDict.getCount()-1 do if finalDict=="" then finalDict=adpDict.getItem(i) else finalDict=finalDict.."|"..adpDict.getItem(i) end end
config.user_dict=finalDict; saveConfig(); service.speak("Dictionary Saved"); dictDlg.dismiss()end; dictDlg.show()end
function checkScriptUpdate(isManual)if isManual then service.speak("Checking for updates...") end
local eff_ver=tonumber(current_version) or 0
local inst_ver=tonumber(prefs.getFloat("installed_update_version",0.0)) or 0
if inst_ver>eff_ver then eff_ver=inst_ver end
task(function(v_url,s_url,c_ver,ign_ver,manual_flag)require "import"import "java.net.URL"import "java.io.BufferedReader"import "java.io.InputStreamReader"local s,remote_ver_str=pcall(function()local url=URL(v_url)local conn=url.openConnection(); conn.setConnectTimeout(10000); conn.setReadTimeout(10000)local reader=BufferedReader(InputStreamReader(conn.getInputStream()))local res=reader.readLine(); reader.close()return res
end)if s and remote_ver_str then
local remote_ver=tonumber(remote_ver_str)if remote_ver and remote_ver>c_ver then
if manual_flag or remote_ver>ign_ver then
local s2,new_script=pcall(function()local url=URL(s_url)local conn=url.openConnection(); conn.setConnectTimeout(15000); conn.setReadTimeout(15000)local reader=BufferedReader(InputStreamReader(conn.getInputStream()))local res=""; local line=reader.readLine()while line do res=res..line.."\n"; line=reader.readLine() end
reader.close()return res
end)if s2 and new_script and #new_script>100 then return "UPDATE_READY",new_script,remote_ver end
else
return "IGNORED",nil,nil
end
else
return "UP_TO_DATE",nil,nil
end
end
return "ERROR",nil,nil
end,update_version_url,update_script_url,eff_ver,ignored_update_version,isManual,function(status,data,new_ver)if status=="UPDATE_READY" then
local builder=AlertDialog.Builder(service)builder.setTitle("Update Available!")builder.setMessage("A new version ("..tostring(new_ver)..") is available.\nUpdate now?\n\n(Your version: "..version_text..")\n\nIf the update does not finish, import main.lua the way you installed this version.")builder.setPositiveButton("YES",{onClick=function(v)local good=false
pcall(function()good=data:find("current_version",1,true)~=nil and data:find("Diamond",1,true)~=nil
end)if not good then
pcall(function() service.speak("Update file damaged. Nothing changed.") end)return
end
local dlen=#data
pcall(function() service.speak("Downloaded "..dlen.." bytes. Writing the file now.") end)local paths={}local function addPath(p)if not p then return end
p=tostring(p)if p=="" then return end
if p:find("/",1,true) and p:sub(-4)==".lua" then paths[#paths+1]=p end
end
pcall(function()if type(debug)=="table" and type(debug.getinfo)=="function" then
addPath(tostring(debug.getinfo(1,"S").source or ""):gsub("^@",""))end
end)pcall(function()if type(service.getLuaPath)=="function" then
local lp=service.getLuaPath()if type(lp)=="string" then addPath(lp) end
end
end)pcall(function() addPath(tostring(service.getLuaDir()).."/"..script_file_name) end)local function setState(kind,a,b,c)pcall(function()prefs.edit().putString("update_state",kind.."|"..tostring(a or "").."|"..tostring(b or "").."|"..tostring(c or "")).commit()end)end
local savedPath,savedSize,lastErr=nil,0,"no writable path found"for i=1,#paths do
local path=paths[i]local dup=false
for j=1,i-1 do if paths[j]==path then dup=true end end
if not dup then
setState("writing",new_ver,dlen,path)local oldText=nil
pcall(function()local of=io.open(path,"r")if of then oldText=of:read("*a"); of:close() end
end)local tmp=path..".new"local w,werr=nil,nil
pcall(function() w,werr=io.open(tmp,"w") end)if w then
local okw,wres=pcall(function() local r=w:write(data); w:close(); return r end)if okw and wres then
local back,backLen=nil,0
pcall(function()local rf=io.open(tmp,"r")if rf then back=rf:read("*a"); rf:close() end
end)if back then backLen=#back end
local complete=back and backLen==dlen and back:find("current_version",1,true)if complete then
pcall(function() os.rename(tmp,path) end)local dest=nil
pcall(function()local df=io.open(path,"r")if df then dest=df:read("*a"); df:close() end
end)if dest and #dest==dlen and dest:find("current_version",1,true) then
savedPath=path; savedSize=#dest
pcall(function()local bk=io.open(path..".bak","w")if bk and oldText then bk:write(oldText); bk:close() end
end)break
else
lastErr="could not replace the file at "..path
end
else
lastErr="wrote "..tostring(backLen).." bytes of "..dlen
end
pcall(function() os.remove(tmp) end)else
lastErr=tostring(wres or "write failed")end
else
lastErr=tostring(werr or "cannot open for writing"):gsub("%.new","")end
end
end
if savedPath then
setState("saved",new_ver,savedSize,savedPath)pcall(function() prefs.edit().putFloat("installed_update_version",new_ver).commit() end)pcall(function() installed_update_version=new_ver end)pcall(function() service.speak("Update saved. "..savedSize.." bytes checked in "..savedPath..". Version "..tostring(new_ver).." is on this phone. Restart the extension.") end)else
setState("failed",lastErr,dlen,"")pcall(function() service.speak("Update not saved. "..lastErr..". Nothing changed, your file is safe.") end)end
end})builder.setNegativeButton("LATER",{onClick=function(v)prefs.edit().putFloat("ignored_update_version",new_ver).commit()ignored_update_version=new_ver
if isManual then service.speak("Update cancelled.") end
end})builder.setNeutralButton("WHAT'S NEW",{onClick=function(v) openWhatsNew() end})local upDlg=builder.create()pcall(function() upDlg.getWindow().setType(2032) end)upDlg.show()elseif status=="UP_TO_DATE" and isManual then
service.speak("Already on the latest version. Version "..tostring(eff_ver).." is installed.")elseif status=="ERROR" and isManual then
service.speak("Failed to connect or fetch updates.")end
end)end
function cmdOn()return prefs.getBoolean("cmd_on",true)~=false
end
function cmdCustom(a)local v=prefs.getString("cmds",""):match(a.."=([^|]+)")if v then v=v:match("^%s*(.-)%s*$") end
return v or ""end
function cmdSet(a,v)local s=prefs.getString("cmds","")s=s:gsub(a.."=[^|]*|?","")if v~="" then s=s..a.."="..v.."|" end
pcall(function() prefs.edit().putString("cmds",s).commit() end)end
local cmdActions={{"del_last","Delete last word"},{"prev_char","Delete previous character"},{"next_char","Delete next character"},{"prev_line","Delete previous line"},{"next_line","Delete next line"},{"prev_para","Delete previous paragraph"},{"next_para","Delete next paragraph"},{"clear","Clear all"},{"copy","Copy all"},{"send","Send message"}}function editCmd(action,label)service.speak(label..". Type the words, then press SAVE. Empty means built in words.")local lay={LinearLayout,orientation="vertical",{TextView,text=label},{EditText,id="edt_cmd",text=cmdCustom(action)},{Button,id="btn_cmd_save",text="SAVE"},{Button,id="btn_cmd_reset",text="RESET to built in"}}local d=LuaDialog(service); d.setView(loadlayout(lay)); d.show()btn_cmd_save.onClick=function()local v=textOf(edt_cmd):match("^%s*(.-)%s*$")cmdSet(action,v)service.speak(v=="" and "Old word is back." or("Saved. Now say: "..v))pcall(function() d.dismiss() end)end
btn_cmd_reset.onClick=function()cmdSet(action,"")service.speak("Old word is back.")pcall(function() d.dismiss() end)end
end
function openCmdSettings()local cl={LinearLayout,orientation="vertical"}table.insert(cl,{TextView,text="Voice Commands"})table.insert(cl,{Switch,id="sw_cmds2",text="Voice commands on"})table.insert(cl,{TextView,text="Stop word for continuous listening"})table.insert(cl,{EditText,id="edt_stopw2",text=prefs.getString("stop_word","")})table.insert(cl,{Button,text="Save stop word",onClick=function()pcall(function() prefs.edit().putString("stop_word",textOf(edt_stopw2):match("^%s*(.-)%s*$")).commit() end)service.speak("Stop word saved.")end})for _,A in ipairs(cmdActions) do
local cur=cmdCustom(A[1])local def=voiceCmds["Default"][A[1]]table.insert(cl,{Button,text=A[2]..": "..(cur~="" and cur or(def and def[1] or "built in")),onClick=function() editCmd(A[1],A[2]) end})end
table.insert(cl,{Button,text="Reset all to defaults",onClick=function()pcall(function() prefs.edit().putString("cmds","").commit() end)service.speak("Commands reset to built in words.")end})local dlg=LuaDialog(service)dlg.setView(loadlayout({LinearLayout,orientation="vertical",{ScrollView,layout_weight=1,cl}}))sw_cmds2.setChecked(cmdOn())pcall(function() sw_cmds2.setOnCheckedChangeListener(luajava.createProxy("android.widget.CompoundButton$OnCheckedChangeListener",{onCheckedChanged=function(v,b) pcall(function() prefs.edit().putBoolean("cmd_on",b).commit() end); service.speak(b and "Voice commands on." or "Voice commands off.") end})) end)dlg.show()end
local wnText=[[What is new. Press Next part.
@@
Short words like haan,na,ji are typed.
@@
Paste works in more apps.
@@
The AI never adds,drops,swaps or reorders your words.
@@
Correction is on by default; AI Correction turns it off. Style: Model Settings.
@@
Spelling comes from your dictionary. Translation needs the Groq key; Deepgram is audio.
@@
AI REPLY gives three replies,you pick one. An empty box uses the chat on screen.
@@
Continuous listening: switch in More Settings. Say stop listening alone to stop. Say write stop listening to type it.
@@
Voice commands: master switch in More Settings. On gives English commands: clear all,send message,new paragraph,delete character,line or paragraph. Hindi too.
@@
Updates: About,Check for updates. It keeps main.lua.bak and settings.
@@
Swap Language flips source and target and is saved. The file must be main.lua; on start it says New fixed version loaded.
@@
]]function openWhatsNew()local parts={}for piece in(wnText.."\n@@"):gmatch("(.-)\n@@") do local q=piece:match("^%s*(.-)%s*$"); if q~="" then parts[#parts+1]=q end end
local at=1
local lay={LinearLayout,orientation="vertical",{TextView,text="What's new"},{ScrollView,layout_weight=1,{TextView,text=table.concat(parts,"\n\n")}},{Button,id="btn_wn_next",text="Next part"},{Button,id="btn_wn_close",text="Close"}}local d=LuaDialog(service); d.setView(loadlayout(lay)); d.show()service.speak(parts[1])btn_wn_next.onClick=function()at=at+1
if parts[at] then service.speak(parts[at]) else at=#parts; service.speak("That was the last part.") end
end
btn_wn_close.onClick=function() pcall(function() d.dismiss() end) end
end
function readChat()if not config.smart_reply then service.speak("Smart reply is off. Turn it on in Settings.") return end
pcall(function() if _G.AIVoiceTypeDlg then _G.AIVoiceTypeDlg.dismiss() end end)task(600,function()pcall(function()_G.chatSend=true
processWithAI("",true,function(r) openSmartReplyOptions(r) end)end)end)end
function openAboutAndInstructions()local dlg
local function closeEverythingAndLaunch(url)if dlg then pcall(function() dlg.dismiss() end) end
if _G.AIVoiceMainDlg then pcall(function() _G.AIVoiceMainDlg.dismiss() end) end
pcall(function()local i=Intent(Intent.ACTION_VIEW,Uri.parse(url))i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)service.startActivity(i)end)end
local contentLayout={LinearLayout,orientation="vertical"}table.insert(contentLayout,{TextView,text="About & Information"})table.insert(contentLayout,{TextView,text="Diamond AI - Advanced Voice Typing\nDeveloper: Tarun Kumar Saini\nCurrent Version: "..version_text})table.insert(contentLayout,{Button,id="btn_check_update",text="🔄 CHECK FOR UPDATES"})table.insert(contentLayout,{Button,id="btn_whats_new",text="🆕 WHAT'S NEW"})table.insert(contentLayout,{Button,id="btn_read_inst",text="📖 READ DETAILED INSTRUCTIONS"})for _,L in ipairs({{"Contact Developer (WhatsApp)","#25D366","https://wa.me/919354437157"},{"Join WhatsApp Group","#128C7E","https://chat.whatsapp.com/Fs9aN5y9Yx3It4awzlVjVm"},{"Join Telegram Channel","#0088cc","https://t.me/diamondtechvision"},{"Diamond Tech Vision (YouTube)","#FF0000","https://www.youtube.com/@Diamond_Tech_Vision.99"}}) do
local url=L[3]table.insert(contentLayout,{Button,text=L[1],backgroundColor=L[2],onClick=function() closeEverythingAndLaunch(url) end})end
local layout={LinearLayout,orientation="vertical",{ScrollView,layout_weight=1,contentLayout},{Button,id="btn_close_about",text="CLOSE"}}dlg=LuaDialog(service); dlg.setView(loadlayout(layout)); local window=dlg.getWindow(); pcall(flags,window)btn_check_update.onClick=function(v) checkScriptUpdate(true) end
btn_whats_new.onClick=function(v) openWhatsNew() end
btn_read_inst.onClick=function(v) openWhatsNew() end
btn_close_about.onClick=function(v) dlg.dismiss() end; dlg.show()end
function openSmartReplyOptions(aiResponse)local parts=type(aiResponse)=="table" and aiResponse or parseReplies(aiResponse)if #parts<3 then
service.speak("No replies. Check the model and internet.")return
end
local opts={parts[1],parts[2],parts[3]}local layout={LinearLayout,orientation="vertical",{TextView,text="Choose a Smart Reply:"},{Button,text="CANCEL",onClick=function() _G.optionsDlg.dismiss() end}}local cols={0xFF4CAF50,0xFFFF9800,0xFF9C27B0}for i=3,1,-1 do
local t=opts[i]table.insert(layout,3,{Button,text=t,backgroundColor=cols[i],onClick=function()local s=_G.chatSend
_G.chatSend=nil
pasteToNode(t)if s then triggerAutoSend() end
_G.optionsDlg.dismiss()end})end
_G.optionsDlg=LuaDialog(service); _G.optionsDlg.setView(loadlayout(layout)); local window=_G.optionsDlg.getWindow(); pcall(flags,window); _G.optionsDlg.show()for i=1,#opts do service.speak(i..". "..opts[i]) end
end
function openSettings()local layout={LinearLayout,orientation="vertical",{ScrollView,layout_weight=1,{LinearLayout,orientation="vertical",{TextView,text="Diamond AI Settings"},{Button,id="btn_model_set",text="Model Settings"},{Button,id="btn_api_set",text="API Keys Setting"},{Button,id="btn_toggle_set",text="More Settings"},{View,layout_height="1dp"},{Button,id="btn_dict",text="Dictionary"},{Button,id="btn_tlearner",text="AI Training (T-Learning)"},{Button,id="btn_about",text="About & Information"},{Button,id="btn_save_main",text="SAVE & CLOSE"}}}}_G.AIVoiceMainDlg=LuaDialog(service); _G.AIVoiceMainDlg.setView(loadlayout(layout)); local window=_G.AIVoiceMainDlg.getWindow(); pcall(flags,window)btn_model_set.onClick=function(v) openModelSettings() end; btn_api_set.onClick=function(v) openApiSettings() end
btn_toggle_set.onClick=function(v) openButtonSettings() end; btn_dict.onClick=function(v) openDictionaryManager() end
btn_tlearner.onClick=function(v) openTLearningManager() end; btn_about.onClick=function(v) openAboutAndInstructions() end
btn_save_main.onClick=function(v) saveConfig(); service.speak("Settings saved"); _G.AIVoiceMainDlg.dismiss() end; _G.AIVoiceMainDlg.show()end
stopMic=function() end
local sr=nil; local recorder=nil; local isRecording=false; local audioFilePath=service.getLuaDir().."/jieshuo_dictation.m4a"function openTypingInterface()local layout={LinearLayout,orientation="vertical",layout_width="fill",{EditText,id="edt_input",hint="Voice typing here...",layout_height="0dp",layout_weight=1,minLines=4,background="#ffffff"},{LinearLayout,orientation="vertical",{Button,id="btn_swap",text=config.source_lang.." to "..config.target_lang,layout_height="60dp"},{LinearLayout,orientation="horizontal",{Button,id="btn_speak",text="SPEAK",layout_weight=1},{Button,id="btn_clear",text="CLEAR",layout_weight=1},{Button,id="btn_cancel",text="CANCEL",layout_weight=1}},{LinearLayout,orientation="horizontal",{Button,id="btn_smart_reply",text="AI REPLY",layout_weight=1},{Button,id="btn_send",text="SEND",layout_weight=1}},{Button,id="btn_record",text="LONG RECORD",layout_height="75dp"},}}_G.AIVoiceTypeDlg=LuaDialog(service); _G.AIVoiceTypeDlg.setView(loadlayout(layout)); _G.AIVoiceTypeDlg.show(); local window=_G.AIVoiceTypeDlg.getWindow(); window.setGravity(Gravity.BOTTOM | Gravity.CENTER_HORIZONTAL); pcall(flags,window)pcall(function() _G.AIVoiceTypeDlg.setOnDismissListener{onDismiss=function() pcall(stopMic) end} end)pcall(function() edt_input.setOnFocusChangeListener{onFocusChange=function(v,has) if has then pcall(stopMic) end end} end)local baseTextBeforeSpeech=""local lastPartial=""local contOn=false
local contGen=0
local contBusy=0
local contQuiet=0
local micOn=false
stopMic=function()contOn=false
contGen=contGen+1
contBusy=0
if sr then pcall(function() sr.cancel() end); pcall(function() sr.destroy() end); sr=nil end
if recorder then pcall(function() recorder.stop() end); pcall(function() recorder.release() end); recorder=nil end
isRecording=false
micOn=false
end
local function stopRecognizer()if sr then pcall(function() sr.cancel() end); pcall(function() sr.destroy() end); sr=nil end
micOn=false
end
local function errSpeech(code)local c=tonumber(code) or 0
if c==6 or c==7 then return "I did not catch that."elseif c==8 then return "Recognizer busy, press Speak."elseif c==9 then return "No microphone permission."elseif c==3 then return "Microphone error."elseif c==1 or c==2 then return "No internet."elseif c==11 or c==12 then return "Language not on the phone."else return "Speech service busy." end
end
local function delChar(dir)local ok=pcall(function()local e=edt_input.getText()local p=edt_input.getSelectionStart()if not p or p<0 then p=e.length() end
if dir<0 then
if p<1 then service.speak("Nothing before the cursor."); return end
local cp=e.codePointBefore(p)e.delete(p-((cp and cp>65535) and 2 or 1),p)else
if p>=e.length() then service.speak("Nothing after the cursor."); return end
local cp=e.codePointAt(p)e.delete(p,p+((cp and cp>65535) and 2 or 1))end
baseTextBeforeSpeech=e.toString()service.speak("Character deleted.")end)triggerFeedback("stop")if not ok then service.speak("Cannot delete here.") end
return true
end
local function delUnit(dir,para)local ok=pcall(function()local e=edt_input.getText()local n=e.length()local p=edt_input.getSelectionStart()if not p or p<0 then p=n end
local function nl(i) return i>=0 and i<n and tostring(e.charAt(i))=="\n" end
local a,b=p,p
if dir<0 then
local i=p-1
if para then
while i>=0 and not(nl(i) and nl(i-1)) do i=i-1 end
a=math.max(0,i)else
if nl(i) then i=i-1 end
while i>=0 and not nl(i) do i=i-1 end
a=i+1
end
else
local i=p
if para then
while i<n and not(nl(i) and nl(i+1)) do i=i+1 end
b=math.min(n,i)else
while i<n and not nl(i) do i=i+1 end
if i<n then i=i+1 end
b=i
end
end
if b<=a then service.speak("Nothing to delete.") return end
e.delete(a,b)pcall(function() edt_input.setSelection(a) end)baseTextBeforeSpeech=e.toString()service.speak("Deleted.")end)triggerFeedback("stop")if not ok then service.speak("Cannot delete here.") end
return true
end
local function putInBox(spokenText)local st=tostring(spokenText or "")if not st:match("%S") then return false end
local currentLang=config.source_lang
local ww=writeWord(st)if ww then st=ww
elseif contOn and isStop(st) then
contOn=false
contGen=contGen+1
triggerFeedback("stop")service.speak("Stopped."..(edt_input.getText().toString():match("%S") and " Words stay in the box. Press Send." or ""))return true
end
if checkVoiceCommand(st,currentLang,"prev_char") then return delChar(-1) end
if checkVoiceCommand(st,currentLang,"next_char") then return delChar(1) end
if checkVoiceCommand(st,currentLang,"clear") then edt_input.setText(""); service.speak("Cleared"); triggerFeedback("stop"); return true end
if checkVoiceCommand(st,currentLang,"del_last") then
local t=baseTextBeforeSpeech:gsub("[%s\n]+$","")if t:find(" ") then t=t:match("^(.*)%s+[^%s]+$") else t="" end
if t=="" then edt_input.setText("") else edt_input.setText(t.." ") end
edt_input.setSelection(edt_input.getText().length()); service.speak("Deleted"); triggerFeedback("stop"); return true
end
if checkVoiceCommand(st,currentLang,"prev_line") then return delUnit(-1,false) end
if checkVoiceCommand(st,currentLang,"next_line") then return delUnit(1,false) end
if checkVoiceCommand(st,currentLang,"prev_para") then return delUnit(-1,true) end
if checkVoiceCommand(st,currentLang,"next_para") then return delUnit(1,true) end
if checkVoiceCommand(st,currentLang,"new_para") then
edt_input.setText(baseTextBeforeSpeech.."\n\n"); edt_input.setSelection(edt_input.getText().length()); triggerFeedback("stop"); return false
end
if checkVoiceCommand(st,currentLang,"copy") then
service.copy(edt_input.getText().toString()); service.speak("Copied"); triggerFeedback("stop"); return true
end
if checkVoiceCommand(st,currentLang,"send") then
contOn=false
contGen=contGen+1
local finalTxt=baseTextBeforeSpeech:gsub("[%s\n]+$","")if finalTxt=="" then finalTxt=edt_input.getText().toString() end
stopRecognizer()if finalTxt=="" then service.speak("Nothing to send"); return true end
if config.offline then processOffline(finalTxt,function(f) pasteToNode(f) end) else processWithAI(finalTxt,false,function(f) pasteToNode(f) end) end
return true
end
edt_input.setText(baseTextBeforeSpeech..st)edt_input.setSelection(edt_input.getText().length())triggerFeedback("stop")return false
end
local startListen,contRestart
local function commit(spokenText)local st=spokenText
if not st or not st:match("%S") then st=lastPartial end
stopRecognizer()if not st or not st:match("%S") then
triggerFeedback("stop")service.speak("I did not catch that.")return
end
local spoke=putInBox(st)if not contOn then return end
contBusy=0
local box=edt_input.getText().toString()baseTextBeforeSpeech=box:gsub("[%s\n]+$","")if baseTextBeforeSpeech~="" then
if config.auto_newline then baseTextBeforeSpeech=baseTextBeforeSpeech.."\n" else baseTextBeforeSpeech=baseTextBeforeSpeech.." " end
end
contRestart(spoke and 1100 or 650,nil)end
startListen=function()stopRecognizer()sr=SpeechRecognizer.createSpeechRecognizer(service)local intent=Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)intent.putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL,RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)intent.putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS,true)intent.putExtra(RecognizerIntent.EXTRA_MAX_RESULTS,5)intent.putExtra(RecognizerIntent.EXTRA_LANGUAGE,speechTag(config.source_lang))intent.putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_COMPLETE_SILENCE_LENGTH_MILLIS,1500)intent.putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_POSSIBLY_COMPLETE_SILENCE_LENGTH_MILLIS,1500)intent.putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_MINIMUM_LENGTH_MILLIS,2000)lastPartial=""local finished=false
local function bestOf(results)local out=nil
pcall(function()local matches=results.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)if matches and matches.size()>0 then
for i=0,matches.size()-1 do
local m=matches.get(i)if m and m:match("%S") then out=m; break end
end
end
end)return out
end
local listener=RecognitionListener{onReadyForSpeech=function() triggerFeedback("start") end,onPartialResults=function(results)local m=bestOf(results)if m then
lastPartial=m
edt_input.setText(baseTextBeforeSpeech..m)edt_input.setSelection(edt_input.getText().length())end
end,onResults=function(results)if finished then return end
finished=true
commit(bestOf(results))end,onError=function(code)if finished then return end
finished=true
local c=tonumber(code) or 0
if(c==6 or c==7) and lastPartial:match("%S") then commit(lastPartial); return end
stopRecognizer()if not contOn then
triggerFeedback("stop")service.speak(errSpeech(c))return
end
if c==8 then
contBusy=contBusy+1
if contBusy>3 then
stopRecognizer()triggerFeedback("stop")service.speak(errSpeech(8))return
end
contRestart(800*contBusy,nil)return
end
contBusy=0
if c~=6 and c~=7 then
contOn=false
triggerFeedback("stop")service.speak(errSpeech(c))return
end
contQuiet=contQuiet+1
if contQuiet % 4==0 then contRestart(600,"Still listening.") else contRestart(600,nil) end
end,}sr.setRecognitionListener(listener)micOn=true
if not pcall(function() sr.startListening(intent) end) then stopRecognizer(); service.speak("Mic error.") end
end
contRestart=function(delay,msg)if not contOn then return end
if msg then
pcall(function() service.speak(msg) end)delay=delay+350+40*#msg
end
contGen=contGen+1
local gen=contGen
task(delay,function()if gen~=contGen or not contOn then return end
startListen()end)end
btn_speak.onClick=function(v)if isRecording then service.speak("Recording on. Press stop."); return end
contBusy=0
contQuiet=0
baseTextBeforeSpeech=edt_input.getText().toString()if baseTextBeforeSpeech~="" then
baseTextBeforeSpeech=baseTextBeforeSpeech:gsub("[%s\n]+$","")if config.auto_newline then baseTextBeforeSpeech=baseTextBeforeSpeech.."\n" else baseTextBeforeSpeech=baseTextBeforeSpeech.." " end
end
contOn=config.cont==true
if contOn then
contGen=contGen+1
local gen=contGen
service.speak("Continuous. Say stop listening.")task(2300,function() if gen==contGen and contOn then startListen() end end)else
startListen()end
end
btn_clear.onClick=function(v) edt_input.setText(""); triggerFeedback("stop") end
btn_cancel.onClick=function(v) local was=micOn or isRecording; pcall(stopMic); _G.targetNode=nil; _G.AIVoiceTypeDlg.dismiss(); if was then service.speak("Mic off.") end end
btn_send.onClick=function(v) pcall(stopMic); local rawTxt=edt_input.getText().toString(); if not rawTxt:match("%S") then service.speak("Nothing to type. Speak first."); return end; if config.offline then processOffline(rawTxt,function(finalTxt) pasteToNode(finalTxt) end) else processWithAI(rawTxt,false,function(finalTxt) pasteToNode(finalTxt) end) end end
btn_smart_reply.onClick=function(v)pcall(stopMic)local rawTxt=edt_input.getText().toString()if not rawTxt:match("%S") then readChat(); return end
service.speak("Making replies.")processWithAI(rawTxt,true,function(aiResponse) openSmartReplyOptions(aiResponse) end)end
btn_swap.onClick=function(v)local s=config.source_lang
config.source_lang=config.target_lang
config.target_lang=s
pcall(function() prefs.edit().putString("stt_locale","").commit() end)saveConfig()v.setText(config.source_lang.." to "..config.target_lang)service.speak(config.source_lang.." to "..config.target_lang)end
btn_record.onClick=function(v)if isRecording then
isRecording=false; btn_record.setText("LONG RECORD"); btn_record.setBackgroundColor(0xFF8E24AA); triggerFeedback("stop")if recorder then pcall(function() recorder.stop(); recorder.release() end); recorder=nil end
processAudioWithAI(audioFilePath,function(rawAudioText) if rawAudioText==nil or rawAudioText=="" then return end; processWithAI(rawAudioText,false,function(finalTxt) pasteToNode(finalTxt) end) end)else
contOn=false; contGen=contGen+1; stopRecognizer(); import "android.media.MediaRecorder"; pcall(function() local file=io.open(audioFilePath,"w"); if file then file:close(); os.remove(audioFilePath) end end); recorder=MediaRecorder(); recorder.setAudioSource(MediaRecorder.AudioSource.VOICE_RECOGNITION); recorder.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4); recorder.setAudioEncoder(MediaRecorder.AudioEncoder.AAC); recorder.setAudioEncodingBitRate(128000); recorder.setAudioSamplingRate(44100); recorder.setOutputFile(audioFilePath)local success,err=pcall(function() recorder.prepare(); recorder.start() end)if success then isRecording=true; btn_record.setText("STOP & SEND"); btn_record.setBackgroundColor(0xFFD32F2F); triggerFeedback("start") else isRecording=false; service.speak("Mic Error"); btn_record.setText("LONG RECORD"); btn_record.setBackgroundColor(0xFF8E24AA); if recorder then recorder.release(); recorder=nil end end
end
end
end
local startOk,startErr=pcall(function()local target=getTargetNode(true)if target then
_G.targetNode=target
openTypingInterface()else
service.speak("Opening Settings")openSettings()end
end)if not startOk then pcall(function() service.speak("Startup error. "..tostring(startErr)) end) end
checkScriptUpdate(false)function onPause() pcall(stopMic) end
function onStop() pcall(stopMic) end
function onDestroy() pcall(stopMic) end
local missing={}for n,f in pairs({["flags"]=flags,["groqPrefs"]=groqPrefs,["pickModel"]=pickModel,["stopMic"]=stopMic,["showError"]=showError,["saveConfig"]=saveConfig,["triggerFeedback"]=triggerFeedback,["getAppProfile"]=getAppProfile,["getChatScreenContext"]=getChatScreenContext,["applyDictionary"]=applyDictionary,["processOffline"]=processOffline,["replyLang"]=replyLang,["parseReplies"]=parseReplies,["processWithAI"]=processWithAI,["processAudioWithAI"]=processAudioWithAI,["triggerAutoSend"]=triggerAutoSend,["getTargetNode"]=getTargetNode,["pasteToNode"]=pasteToNode,["openLanguageSelector"]=openLanguageSelector,["sttTag"]=sttTag,["openLocaleSelector"]=openLocaleSelector,["openModelSettings"]=openModelSettings,["keyAsk"]=keyAsk,["keyVerdict"]=keyVerdict,["openApiSettings"]=openApiSettings,["openButtonSettings"]=openButtonSettings,["openTLearningManager"]=openTLearningManager,["openDictionaryManager"]=openDictionaryManager,["checkScriptUpdate"]=checkScriptUpdate,["cmdOn"]=cmdOn,["cmdCustom"]=cmdCustom,["cmdSet"]=cmdSet,["editCmd"]=editCmd,["openCmdSettings"]=openCmdSettings,["openWhatsNew"]=openWhatsNew,["readChat"]=readChat,["openAboutAndInstructions"]=openAboutAndInstructions,["openSmartReplyOptions"]=openSmartReplyOptions,["openSettings"]=openSettings,["openTypingInterface"]=openTypingInterface}) do if f==nil then missing[#missing+1]=n end end
if type(groqPrefs)~="table" then missing[#missing+1]="groqPrefs" end
diamondAPI={flags=flags,groqPrefs=groqPrefs,pickModel=pickModel,stopMic=stopMic,showError=showError,saveConfig=saveConfig,triggerFeedback=triggerFeedback,getAppProfile=getAppProfile,getChatScreenContext=getChatScreenContext,applyDictionary=applyDictionary,processOffline=processOffline,replyLang=replyLang,parseReplies=parseReplies,processWithAI=processWithAI,processAudioWithAI=processAudioWithAI,triggerAutoSend=triggerAutoSend,getTargetNode=getTargetNode,pasteToNode=pasteToNode,openLanguageSelector=openLanguageSelector,sttTag=sttTag,openLocaleSelector=openLocaleSelector,openModelSettings=openModelSettings,keyAsk=keyAsk,keyVerdict=keyVerdict,openApiSettings=openApiSettings,openButtonSettings=openButtonSettings,openTLearningManager=openTLearningManager,openDictionaryManager=openDictionaryManager,checkScriptUpdate=checkScriptUpdate,cmdOn=cmdOn,cmdCustom=cmdCustom,cmdSet=cmdSet,editCmd=editCmd,openCmdSettings=openCmdSettings,openWhatsNew=openWhatsNew,readChat=readChat,openAboutAndInstructions=openAboutAndInstructions,openSmartReplyOptions=openSmartReplyOptions,openSettings=openSettings,openTypingInterface=openTypingInterface}if #missing>0 then
pcall(function() showError("Startup check","These functions did not load: "..table.concat(missing,", "),"Startup check found missing functions. Details on screen.") end)end