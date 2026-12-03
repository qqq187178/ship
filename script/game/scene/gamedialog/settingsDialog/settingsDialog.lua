settingsDialog=commonDialog:new()

function settingsDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	self.buttonTab={}
    self.buttonItems={}
    self.m_showFriendTime=300
    require "luascript/script/game/scene/gamedialog/helpDialog"
    require "luascript/script/game/scene/gamedialog/settingsDialog/changePasswordDialog"
    require "luascript/script/game/scene/gamedialog/settingsDialog/gameSettingsDialog"
    require "luascript/script/game/scene/gamedialog/settingsDialog/serverListDialog"
    require "luascript/script/game/scene/gamedialog/settingsDialog/bindingAccountDialog"
    require "luascript/script/game/scene/gamedialog/settingsDialog/languageDialog"

    G_ap("public/player/playerPhotoChange")
    G_ap("public/registerPic")
    if G_isGermony() then
        G_ap("movgade/movga_fansForum_Image", 1)
    end
    return nc
end

function settingsDialog:initLayer()

    G_isNeedLoginGooleF5=self

    local function callBack1()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        if G_curPlatName()=="androiduc" then
            local dd = helpDialog:new()
                    local vd = dd:init("panelBg.png", true, CCSizeMake(760,800), CCRect(0,0,400,350),CCRect(168,86,10,10),nil,nil,nil,getlocal("help_title"),false,3);
                    sceneGame:addChild(vd,4)
            else
             local td=changePasswordDialog:new()
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("changePassword"),false,self.layerNum+1)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
    end

    local function callBack2()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        local td=serverListDialog:new()
        local tbArr={getlocal("recentLogin"),getlocal("allServers")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("serverListOpt"),false,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    local function callBack3()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        local td=gameSettingsDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("gameSetting"),false,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    local function callBack4()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        local td = languageDialog:new()
        local params = {layerNum = self.layerNum+1, titleStr = getlocal("choiceLanguage"), width = 560, height = 850, noTouch=true}
        td:init(params)
    end
    local function callBack5()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        if G_loginType==1 then --第三方绑定
             if G_curPlatName()=="0" or G_curPlatName()=="2" or G_curPlatName()=="googleplay" then
                      FBSdkHelper:exitLogin() --facebook
                      G_setTankIsguest("1")
                      base:changeServer()
            elseif G_curPlatName()=="9003079" then
                    if PlatformManage~=nil then
                        PlatformManage:shared():loginOut()
                        base:changeServer()
                        --PlatformManage:shared():switchAccount();
                    end
            elseif (G_curPlatName()=="9002002" and G_Version>=24) or G_curPlatName()=="9002004" then
                if PlatformManage~=nil then
                    PlatformManage:shared():loginOut()
                    --PlatformManage:shared():switchAccount();
                end
            elseif G_curPlatName()=="9001001" or G_curPlatName()=="9001003" then
                  if PlatformManage~=nil then
                        base:changeServer(nil,nil,true)
                        --PlatformManage:shared():switchAccount();
                  end
            else
                if PlatformManage~=nil then
                    PlatformManage:shared():switchAccount();
                    if G_curPlatName()=="9003001" then
                        local thetmpTb={}
                        thetmpTb["action"]="getChannel"
                        local thecjson=G_Json.encode(thetmpTb)
                        local thechannelid = G_accessCPlusFunction(thecjson)
                        local mainChannelID=Split(thechannelid,"_")[1]
                        -- 益玩和鸿蒙渠道，不直接退出游戏，等sdk回调再退出
                        if mainChannelID and (mainChannelID=="82" or mainChannelID=="271") then

                        else
                            base:changeServer()
                        end
                    elseif G_curPlatName()=="9001007" then -- 3k鸿蒙渠道，不直接退出游戏，等sdk回调再退出
                    else
                        base:changeServer()
                    end
                end
             end
        elseif G_loginType == 3 then -- rGame登陆
            G_setTankIsguest("1")
            base:changeServer()
        else --loginType＝2 说明是用的rayjoy账号系统
                      --FBSdkHelper:exitLogin() --facebook
                      G_setTankIsguest("1")
                      base:changeServer()
                      if PlatformManage~=nil then
                       -- base:changeServer()
                        PlatformManage:shared():switchAccount();
                      end
        end
    end
    local function callBack6()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
            if G_curPlatName()=="9001001" or G_curPlatName()=="9001002" or G_curPlatName()=="9001003" or G_curPlatName()=="9002001" or G_curPlatName()=="9002002" or G_curPlatName()=="9002004" or G_curPlatName()=="9001007" then
                if G_Version and (G_curPlatName()=="9002002" and G_Version>=28) or (G_curPlatName()=="9001001" and G_Version>=21) or G_curPlatName()=="9001007" then
                    PlatformManage:shared():contactUs("callMe","","")
                else
                    local function onConfirm()
                        local tmpTb={}
                        tmpTb["action"]="openUrl"
                        tmpTb["parms"]={}
                        tmpTb["parms"]["url"]=G_getIsMustHttps("http://gm.3k.com/?page_code=2&game_id=2&from=sdk")
                        local cjson=G_Json.encode(tmpTb)
                        G_accessCPlusFunction(cjson)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("setting_customeUS"),nil,self.layerNum+1,nil,nil,nil,getlocal("yes"),getlocal("no"))
                end
                do return end
            elseif G_curPlatName()=="9003001" and G_Version>=18 then
                PlatformManage:shared():contactUs("callMe","","")
                do return end
            elseif G_curPlatName()=="9004001" or G_curPlatName()=="9004002" or G_curPlatName()=="9004003" or G_curPlatName()=="9004004" or G_curPlatName()=="9004005" or G_curPlatName()=="9004006" or G_curPlatName()=="9004007" or G_curPlatName()=="9004008" or G_curPlatName()=="9008001" or G_curPlatName()=="9008002" or G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004" or G_curPlatName()=="9004036" then
                if PlatformManage~=nil then
                    PlatformManage:shared():contactUs(G_getIsMustHttps(serverCfg.customerurl),"","")
                    do
                        return
                    end
                end
            elseif G_curPlatName()=="9004010" or G_curPlatName()=="9004011" or G_curPlatName()=="9004012" or G_curPlatName()=="9004013" or G_curPlatName()=="9004014" or G_curPlatName()=="9004015" or G_curPlatName()=="9004016" or G_curPlatName()=="9004017" or G_curPlatName()=="9004018" or G_curPlatName()=="9004019" or G_curPlatName()=="9004020" or G_curPlatName()=="9004021" or G_curPlatName()=="9004022" or G_curPlatName()=="9004023" or G_curPlatName()=="9004024" or G_curPlatName()=="9004025" or G_curPlatName()=="9004026" or G_curPlatName()=="9004027" or G_curPlatName()=="9004028" or G_curPlatName()=="9004029" or G_curPlatName()=="9004030" or G_curPlatName()=="9004035" then

                  local tmpTb={}
                  tmpTb["action"]="openUrl"
                  tmpTb["parms"]={}
                  tmpTb["parms"]["url"]=G_getIsMustHttps(serverCfg.customerurl)
                  local cjson=G_Json.encode(tmpTb)
                  G_accessCPlusFunction(cjson)

                  do
                    return
                  end
            elseif G_curPlatName()=="9004031" then
                local tmpTb={}
                  tmpTb["action"]="openUrl"
                  tmpTb["parms"]={}
                  tmpTb["parms"]["url"]=G_getIsMustHttps("https://www.facebook.com/gamexddkt/")
                  local cjson=G_Json.encode(tmpTb)
                  G_accessCPlusFunction(cjson)
                  do
                    return
                  end
            elseif G_curPlatName()=="9004032" then
                local tmpTb={}
                tmpTb["action"]="openUrl"
                tmpTb["parms"]={}
                tmpTb["parms"]["url"]=G_getIsMustHttps("http://mobile.pubgame.tw/help/cs.do?accessKey=#accessKey#&utm_source=pg&utm_medium=widget")
                local cjson=G_Json.encode(tmpTb)
                G_accessCPlusFunction(cjson)
                do
                    return
                end
            end

            local td=smallDialog:new()
            local str1 = getlocal("optContactUs")
            local str2 = platFormCfg.contactUsInfo
            local tabStr ={}
            if type(str2)==type(table) and G_getCurChoseLanguage() ~= "tu"then
                 str2 =str2[G_getCurChoseLanguage()]
                 tabStr = {str2,str1}
            elseif G_getCurChoseLanguage() =="tu" then                
                tabStr = str2
            else
                tabStr ={str2,str1}
            end
            
            local textSize=28
            if G_getCurChoseLanguage()=="ru" then
                textSize=25
            end


            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,textSize,tabColor)
            --dialog:setPosition(getCenterPoint(sceneGame))
            sceneGame:addChild(dialog,self.layerNum+1)
        end
    local function callBack7()
        
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        if G_curPlatName()=="9007001" or G_curPlatName()=="9007002" or G_curPlatName()=="9007006" or G_curPlatName()=="9007008" or G_curPlatName()=="9007010" or G_curPlatName()=="9007012"  or G_curPlatName()=="9007013"  or G_curPlatName()=="9007015"   or G_curPlatName()=="9007017"  or G_curPlatName()=="9007019" or G_curPlatName()=="9007021" or G_curPlatName()=="9007023" then
            if PlatformManage~=nil then
                -- base:changeServer()
                -- G_showLoginLoading()
                G_showLoginLoading()
                PlatformManage:shared():showLogin()
                
                do
                    return
                end
            end
        end
        
            if G_loginType==2 then --绑定邮箱方式登录

                    if platCfg.platCfgLoginSceneBtnType[G_curPlatName()]==8 then
                                local function selectTypeHandler(stype)
                                        if stype==1 then --facebook绑定
                                                local tmpTb={}
                                                tmpTb["action"]="bindAccout"
                                                tmpTb["parms"]={}
                                                tmpTb["parms"]["type"]="facebook"
                                                tmpTb["parms"]["callbackHandler"]="bindFacebookAccount"
                                                local cjson=G_Json.encode(tmpTb)
                                                G_accessCPlusFunction(cjson)
                                        else --自定义账号绑定
                                                 local td=bindingAccountDialog:new()
                                                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("bindAccount"),false,self.layerNum+1)
                                                sceneGame:addChild(dialog,self.layerNum+1)
                                                
                                                if G_curPlatName()~="9013002" then
                                                    local tmpTb={}
                                                    tmpTb["action"]="bindAccout"
                                                    tmpTb["parms"]={}
                                                    tmpTb["parms"]["type"]="sdk"
                                                    tmpTb["parms"]["callbackHandler"]="bindRaySdkAccount"
                                                    local cjson=G_Json.encode(tmpTb)
                                                    G_accessCPlusFunction(cjson)
                                                end

                                        end
                                end
                                local td=smallDialog:showBindingSureDialog("panelBg.png",CCSizeMake(600,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),false,self.layerNum+1,selectTypeHandler,getlocal("bindAccount"))
                                --sceneGame:addChild(td,self.layerNum+1)
                    elseif platCfg.platCfgLoginSceneBtnType[G_curPlatName()]==9 then
                                local td=bindingAccountDialog:new()
                                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("bindAccount"),false,self.layerNum+1)
                                sceneGame:addChild(dialog,self.layerNum+1)
                    end
            elseif G_loginType==1 then --第三方平台方式登录
                  
                  local function bindCbackHandler(fn,fbid)
                        G_cancleLoginLoading()
                        if fbid~="" then --账号绑定成功
                                    ------以下调用http绑定账号
                                 if G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" or G_curPlatName()=="9004008" or G_curPlatName()=="9004014" or G_curPlatName()=="9004015" or G_curPlatName()=="9004028" or G_curPlatName()=="9008001" or G_curPlatName()=="9008002"  or G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004" then
                                     
                                 else
                                    G_bindUserACCount(fbid)
                                 end
                                    ------以上调用http获取uid和token
                        end
                  end
                  if G_loginType==1 then --第三方账号
                         if G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" or G_curPlatName()=="9004008" or G_curPlatName()=="9004014" or G_curPlatName()=="9004015" or G_curPlatName()=="9004028" or G_curPlatName()=="9008001" or G_curPlatName()=="9008002" or G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004" then
                            G_showLoginLoading(10)
                            local fbid=FBSdkHelper:bindAccout(bindCbackHandler) --facebook账号
                        elseif G_curPlatName()=="9006001" or G_curPlatName()=="9006002" then
                            local tmpTb={}
                            tmpTb["action"]="bindAccout"
                            tmpTb["parms"]={}
                            tmpTb["parms"]["type"]="facebook"
                            tmpTb["parms"]["callbackHandler"]="bindFacebookAccount"
                            local cjson=G_Json.encode(tmpTb)
                            G_accessCPlusFunction(cjson)

                         elseif G_curPlatName()=="1" then  --快用平台
                            if PlatformManage~=nil then
                                base:changeServer()
                                PlatformManage:shared():showLogin()
                            end
                         elseif G_curPlatName()=="memoriki" or G_curPlatName()=="efunandroidmemoriki" or G_curPlatName()=="android360ausgoogle" then
                             if PlatformManage~=nil then
                                local function bindResultHandler()
                                          local function bindCallBack(fn,sdata)
                                                 base:checkServerData(sdata) 
                                                 global.accountIsBind=true
                                                 smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("congratulation")..getlocal("bindSuccess"),nil,5)
                                                            end
                                          socketHelper:bindingAccount(bindCallBack)
                                end
                                PlatformManage:shared():bindAccount(bindResultHandler,"","","")
                            end 
                         end
                  end

            end
    end

    local function callBack8()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        if  G_curPlatName()=="0" or G_curPlatName()=="9004001" or G_curPlatName()=="9004002" or G_curPlatName()=="9004003" or G_curPlatName()=="9004004" or G_curPlatName()=="9004005" or G_curPlatName()=="9004006" or G_curPlatName()=="9004007" or G_curPlatName()=="9004008" or G_curPlatName()=="9004010" or G_curPlatName()=="9004011" or G_curPlatName()=="9004012" or G_curPlatName()=="9004013" or G_curPlatName()=="9004014" or G_curPlatName()=="9004015" or G_curPlatName()=="9004016" or G_curPlatName()=="9004017" or G_curPlatName()=="9004018" or G_curPlatName()=="9004019" or G_curPlatName()=="9004020" or G_curPlatName()=="9004021" or G_curPlatName()=="9004022" or G_curPlatName()=="9004023" or G_curPlatName()=="9004024" or G_curPlatName()=="9004025" or G_curPlatName()=="9004026" or G_curPlatName()=="9004027" or G_curPlatName()=="9004028" or G_curPlatName()=="9004029" or G_curPlatName()=="9004030" or G_curPlatName()=="9004032" or G_curPlatName()=="9004035" or G_curPlatName()=="9004036" then
                    local tmpTb={}
                    tmpTb["action"]="openUrl"
                    tmpTb["parms"]={}
                    tmpTb["parms"]["url"]=G_getIsMustHttps(serverCfg.bbsurl)
                    local cjson=G_Json.encode(tmpTb)
                    G_accessCPlusFunction(cjson)
                    do
                        return
                    end
         elseif G_curPlatName()=="9004031" then
                local tmpTb={}
                  tmpTb["action"]="openUrl"
                  tmpTb["parms"]={}
                  tmpTb["parms"]["url"]=G_getIsMustHttps("https://www.facebook.com/gamexddkt/")
                  local cjson=G_Json.encode(tmpTb)
                  G_accessCPlusFunction(cjson)
                  do
                    return
                  end

        end
    end
    
    local function callBack9()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        if  (G_curPlatName()=="9004001" or G_curPlatName()=="9004002" or G_curPlatName()=="9004003" or G_curPlatName()=="9004004" or G_curPlatName()=="9004005" or G_curPlatName()=="9004006" or G_curPlatName()=="9004007" or G_curPlatName()=="9004008" or G_curPlatName()=="9004010" or G_curPlatName()=="9004011" or G_curPlatName()=="9004012" or G_curPlatName()=="9004013" or G_curPlatName()=="9004014" or G_curPlatName()=="9004015" or G_curPlatName()=="9004016" or G_curPlatName()=="9004017" or G_curPlatName()=="9004018" or G_curPlatName()=="9004019" or G_curPlatName()=="9004020" or G_curPlatName()=="9004021" or G_curPlatName()=="9004022" or G_curPlatName()=="9004023" or G_curPlatName()=="9004024" or G_curPlatName()=="9004025" or G_curPlatName()=="9004026" or G_curPlatName()=="9004027" or G_curPlatName()=="9004028" or G_curPlatName()=="9004029" or G_curPlatName()=="9004030" ) or (G_curPlatName()=="9011001" or G_curPlatName()=="9011002" or G_curPlatName()=="9011003" or G_curPlatName()=="9011004" or G_curPlatName()=="9011005" or G_curPlatName()=="9011006" ) or G_curPlatName()=="9014001" or G_curPlatName()=="9014002" or G_curPlatName()=="9004035" or G_curPlatName()=="9004036"  then
                    local tmpTb={}
                    tmpTb["action"]="openUrl"
                    tmpTb["parms"]={}
                    tmpTb["parms"]["url"]=G_getIsMustHttps(serverCfg.facebookurl)
                    local cjson=G_Json.encode(tmpTb)
                    G_accessCPlusFunction(cjson)
                    do
                        return
                    end
         elseif G_curPlatName()=="9004031" then
                local tmpTb={}
                  tmpTb["action"]="openUrl"
                  tmpTb["parms"]={}
                  tmpTb["parms"]["url"]=G_getIsMustHttps("https://www.facebook.com/gamexddkt/")
                  local cjson=G_Json.encode(tmpTb)
                  G_accessCPlusFunction(cjson)
                  
                  do
                        return
                  end
         elseif G_curPlatName()=="9004032" then
                local tmpTb={}
                tmpTb["action"]="openUrl"
                tmpTb["parms"]={}
                tmpTb["parms"]["url"]=G_getIsMustHttps("https://www.facebook.com/com.pubgame.cjzj/")
                local cjson=G_Json.encode(tmpTb)
                G_accessCPlusFunction(cjson)

                do
                    return
                end

        end
    end

    local function callBack13()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        if  G_curPlatName()=="0" or G_curPlatName()=="9004001" or G_curPlatName()=="9004002" or G_curPlatName()=="9004003" or G_curPlatName()=="9004004" or G_curPlatName()=="9004005" or G_curPlatName()=="9004006" or G_curPlatName()=="9004007" or G_curPlatName()=="9004008" or G_curPlatName()=="9004010" or G_curPlatName()=="9004011" or G_curPlatName()=="9004012" or G_curPlatName()=="9004013" or G_curPlatName()=="9004014" or G_curPlatName()=="9004015" or G_curPlatName()=="9004016" or G_curPlatName()=="9004017" or G_curPlatName()=="9004018" or G_curPlatName()=="9004019" or G_curPlatName()=="9004020" or G_curPlatName()=="9004021" or G_curPlatName()=="9004022" or G_curPlatName()=="9004023" or G_curPlatName()=="9004024" or G_curPlatName()=="9004025" or G_curPlatName()=="9004026" or G_curPlatName()=="9004027" or G_curPlatName()=="9004028" or G_curPlatName()=="9004029" or G_curPlatName()=="9004030" or G_curPlatName()=="9004032" or G_curPlatName()=="9004035" or G_curPlatName()=="9004036" then
                    local tmpTb={}
                    tmpTb["action"]="openUrl"
                    tmpTb["parms"]={}
                    tmpTb["parms"]["url"]=G_getIsMustHttps(serverCfg.discussurl)
                    local cjson=G_Json.encode(tmpTb)
                    G_accessCPlusFunction(cjson)
                    do
                        return
                    end
                    
        elseif G_curPlatName()=="9004031" then
                local tmpTb={}
                  tmpTb["action"]="openUrl"
                  tmpTb["parms"]={}
                  tmpTb["parms"]["url"]=G_getIsMustHttps("https://www.facebook.com/gamexddkt/")
                  local cjson=G_Json.encode(tmpTb)
                  G_accessCPlusFunction(cjson)
                  do
                    return
                  end

        end
    end


    local function callBack14()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
            local tmpTb={}
            tmpTb["action"]="showCustomPanel"
            tmpTb["parms"]={}
            tmpTb["parms"]["type"]="1"
            tmpTb["parms"]["value"]="customPanel"
            local cjson=G_Json.encode(tmpTb)
            G_accessCPlusFunction(cjson)
            
            do return end
        end
        local tmpTb={}
        tmpTb["action"]="openUrl"
        tmpTb["parms"]={}
        tmpTb["parms"]["url"]=G_getIsMustHttps(serverCfg.facebookurl)
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end
    local function callBack15()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
          local tmpTb={}
          tmpTb["action"]="openUrlInAppWithClose"
          tmpTb["parms"]={}
          tmpTb["parms"]["connect"]=G_getIsMustHttps("http://tank-korea-in.raysns.com/tankheroclient/tankHtml/koAgreement.html?a="..math.random(1,10000))
          local cjson=G_Json.encode(tmpTb)
          G_accessCPlusFunction(cjson)
    end

    local function callBack16()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        
        local function showPlayerPhotoDialog()
            G_showPlayerPhotoDialog(self.layerNum)
        end
        if playerVoApi:picListIsInit() == true then
            showPlayerPhotoDialog()
        else
            local function afterGetList()
                showPlayerPhotoDialog()
            end
            playerVoApi:getPlayerPhotoList(afterGetList)
        end 
    end
    local function callBack17()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end

        -- if base.register == 1 and playerVoApi:getPlayerAge() ~= nil then
        --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("realNameRegister_finished"),30)
        -- else
            require "luascript/script/game/gamemodel/realNameRegister/realNameRegisterVoApi" 
            smallDialog:showRealNameRegisterDialog("PanelHeaderPopup.png",CCSizeMake(550,600),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1)
        -- end
    end
    local function callBack18()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        playerVoApi:showPowerGuideDialog(self.layerNum+1)
    end
    
    local function callBack19()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        local function sendFeedCallback()

        end
        local feedChannel="300008"
        G_sendFeed(1,sendFeedCallback,feedChannel)
    end

    local function callBack20()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
       smallDialog:showGoogleControllerDialog(CCSizeMake(300,200),true,self.layerNum+1)
    end

    local function callBack21()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
       smallDialog:showFansForumsDialog(CCSizeMake(400,250),true,self.layerNum+1)
    end
    local function callBack24()--helpShift
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["todo"]="helpShift"
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end

    local function callBack24()--helpShift
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["todo"]="helpShift"
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end
    local function callBack25()
        G_bindEmail()
    end
    local function callBack26()
        local tmpTb={}
        tmpTb["action"]="openUrl"
        tmpTb["parms"]={}
        tmpTb["parms"]["url"]=G_getIsMustHttps("http://livezilla.movga.com/chat.php")
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end
    local function callBack27()
        local textStr=G_getGUID()
        if textStr and textStr~="" then
            G_copyToClipboard(textStr)
        end
    end

    -- 隐私政策3k
    local function callBack28()
        if G_checkShowKKKPersonBtn() == true then
            G_kkkPrivacyHandler("privacyUrl")
        else
            G_openPrivacyView()
        end
    end

    -- 删除账号
    local function callBack29()
        if G_isGermony() then
            if G_checkShowMovgaDeleteUserBtn() == "1" then
                G_backToLoginScene()
                sceneGame:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.6), CCCallFunc:create(function ( ... )
                    local tmpTb={}
                    tmpTb["action"]="customAction"
                    tmpTb["parms"]={}
                    tmpTb["parms"]["type"]="deleteUser"
                    tmpTb["parms"]["userId"]=base.platformUserId
                    local cjson=G_Json.encode(tmpTb)
                    G_accessCPlusFunction(cjson)	
                end)))
            end
        else
            G_deleteAccountHandler() 
        end
    end

    -- 个人信息清单3k
    local function callBack30()
        G_kkkPrivacyHandler("personUrl")
    end

    -- 第三方信息共享清单3k
    local function callBack31()
        G_kkkPrivacyHandler("shareUrl")
    end

    -- 3k青少年模式按钮
    local function callBack32()
        G_open3kYoungMode()
    end

    -- 3k账号解绑按钮（鸿蒙包）
    local function callBack33()
        deviceHelper:luaPrint("showUnbindFor3k...")
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="showUnbindFor3k"
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end

    --b1-b7 "修改密码","服务器列表","游戏设置",“选择语言”,"更换账号",联系我们","绑定账号"
    --b8 巴哈论坛
    --b9 facebook
    --b10 指南
    --b11 账号管理
    --b12 帮助
    --b13 港台讨论区
    --b14 俄罗斯VK
    --b15 韩国需求的协议展示
    --b16 更改人物头像
    --b17 实名认证
    --b18 提升战斗力

    --b20 google 阿拉伯
    --b23 Google排行榜
    --b25 德国绑定邮箱
    --b26 德国在线客服
    --b27 3k复制绑定id
    --b28 3k隐私政策
    --b29 删除账号 ios
    --b33 3k账号解绑（鸿蒙包）

    self.buttonTb={
    b1={icon="ChangePassword.png",icon1="ChangePassword_Down.png",name="changePassword",callBack=callBack1},
    b2={icon="ServeIcon.png",icon1="ServeIcon_Down.png",name="serverListOpt",callBack=callBack2},
    b3={icon="SetUpIcon.png",icon1="SetUpIcon_Down.png",name="gameSetting",callBack=callBack3},
    b4={icon="LanguageIcon.png",icon1="LanguageIcon_Down.png",name="choiceLanguage",callBack=callBack4},
    b5={icon="ChangeBtn.png",icon1="ChangeBtn_Down.png",name="changeAccount",callBack=callBack5},
    b6={icon="ContactBtn.png",icon1="ContactBtn_Down.png",name="optContactUs",callBack=callBack6},
    b7={icon="ChangePassword.png",icon1="ChangePassword_Down.png",name="bindAccount",callBack=callBack7},
    b8={icon="bahaBtn.png",icon1="bahaBtn.png",name="directToBBS",callBack=callBack8},
    b9={icon="facebookBtn.png",icon1="facebookBtn.png",name="facebookBtn",callBack=callBack9},
    b10={icon="mainBtnHelp.png",icon1="mainBtnHelp_Down.png",name="settingFAQ",callBack=callBack8},
    b11={icon="ChangePassword.png",icon1="ChangePassword_Down.png",name="accountManagement",callBack=callBack8},
    b12={icon="ChangePassword.png",icon1="ChangePassword_Down.png",name="help",callBack=callBack7},
    b13={icon="discussBtn.png",icon1="discussBtn.png",name="discuss_tw",callBack=callBack13},
    b14={icon="VK.png",icon1="VK_down.png",name="facebookBtn",callBack=callBack14},
    b15={icon="mainBtnHelp.png",icon1="mainBtnHelp_Down.png",name="agreement",callBack=callBack15},
    b16={icon="settings_changePic1.png",icon1="settings_changePic2.png",name="player_photo_title",callBack=callBack16},
    b17={icon="registerPic.png",icon1="registerPic_Down.png",name="realNameRegister",callBack=callBack17},
    b18={icon="fightUpgradeBtn.png",icon1="fightUpgradeBtn_Down.png",name="fightUpgrade",callBack=callBack18},
    b19={icon="facebook.png",icon1="facebook.png",name="read_email_report_share",callBack=callBack19},
    b20={icon="games_controller.png",icon1="games_controller_Down.png",name="google_controller",callBack=callBack20},
    b21={icon="FansForumIcon.png",icon1="FansForumIcon_Down.png",name="Fansforum",callBack=callBack21},
    b24={icon="ContactBtn.png",icon1="ContactBtn_Down.png",name="optContactUs",callBack=callBack24},
    b25={icon="realNameBtn.png",icon1="realNameBtn_down.png",name="movgaBindEmail_bnt1",callBack=callBack25},
    b26={icon="movga_GM.png",icon1="movga_GM_Down.png",name="movga_GM",callBack=callBack26},
    b27={icon="3k_bindGuid.png",icon1="3k_bindGuid2.png",name="bindGuid",callBack=callBack27},
    b28={icon="3kPrivacyBtn.png",icon1="3kPrivacyBtn.png",name="kkk_yinsi",callBack=callBack28},
    b29={icon="platDeleteAccount.png",icon1="platDeleteAccount.png",name="platDeleteAccount",callBack=callBack29},
    b30={icon="3kPersonInfoBtn.png",icon1="3kPersonInfoBtn.png",name="kkk_personInfo",callBack=callBack30},
    b31={icon="3kThirdInfoBtn.png",icon1="3kThirdInfoBtn.png",name="kkk_thirdInfo",callBack=callBack31},
    b32={icon="3kYoungBtn.png",icon1="3kYoungBtn.png",name="null",callBack=callBack32},
    b33={icon="3kUnBindBtn.png",icon1="3kUnBindBtn.png",name="btnUnBind3k_ohos",callBack=callBack33},
    }

    self:updateShowBtn()
    
end

function settingsDialog:updateShowBtn()
    self.buttonTbList={"b1","b2","b3","b4","b5","b6","b7"}
    

    if platCfg.platSettingCfg[G_curPlatName()]~=nil then
        self.buttonTbList=platCfg.platSettingCfg[G_curPlatName()]
        if (G_curPlatName()=="9005001" and G_Version<12) or (G_curPlatName()=="9005002" and G_Version<12) or G_curPlatName()=="9005047" then
            for k,v in pairs(self.buttonTbList) do
                if v=="b25" then
                    table.remove(self.buttonTbList,k)
                end
            end
        elseif (G_curPlatName()=="9001001" and G_Version<23) or (G_curPlatName()=="9002002" and G_Version<31) or (G_curPlatName()=="9003001" and G_Version<20) then
            for k2,v2 in pairs(self.buttonTbList) do
                if v2=="b27" then
                    table.remove(self.buttonTbList,k2)
                end
            end
        end
    end
    
    local has17 = false
    local cloneTbList = {}
    for k,v in pairs(self.buttonTbList) do
        if base.changepic == 0 and v == "b16" then
            print("更换头像开关关闭时，该开关不显示~")
        elseif base.movgaGM == 0 and v == "b26" then
            print("德国在线客服开关关闭时，该按钮不显示")
        else
            if v == "b17" then
                has17 = true
                if base.auth == 1 then
                    table.insert(cloneTbList,v)
                end
            elseif v=="b20" then
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/arab_googleImage.plist")
                if G_isSendAchievementToGoogleNew()==true then
                    table.insert(cloneTbList,v)
                end
            else
                table.insert(cloneTbList,v)
            end
        end
    end
    if has17 == false and base.auth == 1 then
        table.insert(cloneTbList,"b17")
    end

    for k,v in pairs(cloneTbList) do
        if k and v and v=="b6" then
            if  G_curPlatName()=="9003001" or G_curPlatName()=="0" then
                local thetmpTb={}
                thetmpTb["action"]="getChannel"
                local thecjson=G_Json.encode(thetmpTb)
                local thechannelid = G_accessCPlusFunction(thecjson)
                local mainChannelID=Split(thechannelid,"_")[1]
                if (mainChannelID and (mainChannelID=="82"))  then
                    table.remove(cloneTbList,k)
                end
            end
        end
    end

    for k = #cloneTbList, 1, -1 do
        local v = cloneTbList[k]
        if v == "b28" then
            if G_isShowPrivacyBtn() == false and G_checkShowKKKPersonBtn() == false then
                table.remove(cloneTbList, k)
            end
        end
    end

    for k = #cloneTbList, 1, -1 do
        local v = cloneTbList[k]
        if v == "b30" or v == "b31" then
            if G_checkShowKKKPersonBtn() == false then
                table.remove(cloneTbList, k)
            end
        elseif v == "b32" then
            local str = G_get3kYoungBtnStr()
            if G_checkIsSameString(str,"") then
                table.remove(cloneTbList, k)
            end
        elseif v == "b33" then
            if G_checkIsBindFor3k() == "" then
                table.remove(cloneTbList, k)
            end
        end
    end

    self.buttonTbList = cloneTbList
    for k,v in pairs(self.buttonTbList) do
        if (G_curPlatName()=="9004008" or G_curPlatName()=="9004014" or G_curPlatName()=="9004015" or  G_curPlatName()=="9004028") and G_Version<5 then
            if (v=="b1" or v=="b7") then
                table.remove(self.buttonTbList,k)
            end
        end
        if  G_curPlatName()=="9003001" or G_curPlatName()=="0" then
            local thetmpTb={}
            thetmpTb["action"]="getChannel"
            local thecjson=G_Json.encode(thetmpTb)
            local thechannelid = G_accessCPlusFunction(thecjson)
            local mainChannelID=Split(thechannelid,"_")[1]
            if v=="b5" then
                if (mainChannelID and mainChannelID=="22")  then
                    table.remove(self.buttonTbList,k)
                end
            end
        end

        -- 德国的删除账号按钮在platCfg里面配置了，所以如果没开开关或者不是新包，需要移除掉该按钮
        if v == "b29" and G_isGermony() == true then
            if G_checkSwitchOpen("deleteAccountSwitch") == false or G_checkShowMovgaDeleteUserBtn() ~= "1" then
                table.remove(self.buttonTbList,k)
            end
        end
    end

    -- 国内添加删除账号按钮
    if G_isGermony() ~= true then
        if G_checkSwitchOpen("deleteAccountSwitch") == true then
            table.insert(self.buttonTbList, "b29")
        end
    end
end


--设置对话框里的tableView
function settingsDialog:initTableView()
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-30))
    self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSize.height-120))
    self:initLayer()

    local uidLb=GetTTFLabelWrap(getlocal("uidIs",{playerVoApi:getUid()}),G_t11,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    uidLb:setPosition(ccp(G_VisibleSizeWidth/2,100))
    self.bgLayer:addChild(uidLb,2)

    local function eventHandler( ... )
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(eventHandler)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-60,self.bgLayer:getContentSize().height-260),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(30,130))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:tick()
    
end

function settingsDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        local cellHeight = 60
        if idx== 0 then
            if self.buttonTbList and SizeOfTable(self.buttonTbList)>0 then
                cellHeight = math.ceil(SizeOfTable(self.buttonTbList)/4)*150+60
            end
        elseif idx ==1 then
            if self.mainuiBtnList and SizeOfTable(self.mainuiBtnList)>0 then
                cellHeight = math.ceil(SizeOfTable(self.mainuiBtnList)/4)*150+60
            end
        end
        tmpSize=CCSizeMake(G_VisibleSizeWidth-60,cellHeight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        local cellHeight = 60
        if idx== 0 then
            if self.buttonTbList and SizeOfTable(self.buttonTbList)>0 then
                cellHeight = math.ceil(SizeOfTable(self.buttonTbList)/4)*150+50
            end
        elseif idx ==1 then
            if self.mainuiBtnList and SizeOfTable(self.mainuiBtnList)>0 then
                cellHeight = math.ceil(SizeOfTable(self.mainuiBtnList)/4)*150+50
            end
        end


        cell:setContentSize(CCSizeMake(G_VisibleSizeWidth-80,cellHeight))

        local bgSp=CCSprite:createWithSpriteFrameName("groupSelf.png");
        bgSp:setPosition(cell:getContentSize().width/2,cellHeight-20)
        bgSp:setScaleY(60/bgSp:getContentSize().height)
        bgSp:setScaleX(1200/bgSp:getContentSize().width)
        cell:addChild(bgSp,1)

        local titleLb = GetTTFLabelWrap("",G_t9,CCSizeMake(cell:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        titleLb:setPosition((bgSp:getContentSize().width)/2,(bgSp:getContentSize().height)/2)
        titleLb:setScaleY(bgSp:getContentSize().height/60)
        titleLb:setScaleX(bgSp:getContentSize().width/1200)
        bgSp:addChild(titleLb,2)
        titleLb:setColor(G_ColorGreen)

        -- local titleLb = GetTTFLabelWrap("",30,CCSizeMake(cell:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        -- titleLb:setPosition(cell:getContentSize().width/2,cellHeight-10)
        -- cell:addChild(titleLb,2)
        -- titleLb:setColor(G_ColorGreen)

        if idx==0 then
            titleLb:setString(getlocal("gameSetting"))
            for k,v in pairs(self.buttonTbList) do
                local btnTextSize = G_t4
                if G_getCurChoseLanguage()=="ru" then
                    btnTextSize = 20
                end
                local buttonItem=GetButtonItem(self.buttonTb[v].icon,self.buttonTb[v].icon1,self.buttonTb[v].icon1,self.buttonTb[v].callBack)
                -- local btnLabel=buttonItem:getChildByTag(k+100)
                -- btnLabel=tolua.cast(btnLabel,"CCLabelTTF")
                local addLbY=0
                if v=="b25" then
                    addLbY=20
                end
                local btnStr = getlocal(self.buttonTb[v].name)
                if v=="b32" then
                    btnStr = G_get3kYoungBtnStr()
                elseif v=="b33" then
                    btnStr = G_checkIsBindFor3k()
                end
                local btnLabel=GetTTFLabelWrap(btnStr,btnTextSize,CCSizeMake(140,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                btnLabel:setPosition(ccp(buttonItem:getContentSize().width/2,-addLbY))
                buttonItem:addChild(btnLabel)

                local pIconX = 65+((k-1)%4)*150
                local pIconY = cellHeight - (math.floor((k-1)/4))*150-100

                local buttonMenu=CCMenu:createWithItem(buttonItem);
                buttonMenu:setTouchPriority(-(self.layerNum-1)*20-3)
                -- buttonMenu:setPosition(ccp(90+110*(width-1),cellHeight-100-math.ceil(k/2)*110))
                if v=="b7" then
                    pIconX = 65
                    pIconY = cellHeight-100
                    if G_curPlatName()=="9005001" or  G_curPlatName()=="9005002" or G_curPlatName()=="9005047" or G_curPlatName()=="9004008" or  G_curPlatName()=="9004028" or G_curPlatName()=="9007001" or G_curPlatName()=="9007002" or G_curPlatName()=="9007012" or G_curPlatName()=="9007006" or G_curPlatName()=="9007008" or G_curPlatName()=="9007010" or G_curPlatName()=="9007013" or G_curPlatName()=="9007015" or G_curPlatName()=="9007017" or G_curPlatName()=="9007019" or G_curPlatName()=="9007021" or G_curPlatName()=="9007023" then
                    else
                        G_addFlicker(buttonItem,2.2,2.2)
                    end
                end
                buttonMenu:setPosition(ccp(pIconX,pIconY))
                cell:addChild(buttonMenu)

                -- btnLabel:setPosition(ccp(pIconX,pIconY-70))
                -- cell:addChild(btnLabel)

                self.buttonItems[tonumber(RemoveFirstChar(v))]=buttonItem
                self.buttonTab[tonumber(RemoveFirstChar(v))]=buttonMenu

            end

        elseif idx==1 then
            -- titleLb:setString(getlocal("otherText"))
            -- for k,v in pairs(self.mainuiBtnList) do
            --     local btnTextSize = 25
            --     if G_getCurChoseLanguage()=="pt" then
            --         btnTextSize = 22
            --     end
            --     local buttonItem=GetButtonItem(self.mainUIBTNTb[v].bName1,self.mainUIBTNTb[v].bName2,self.mainUIBTNTb[v].bName2,self.mainUIBTNTb[v].callback)
            --     -- local btnLabel=buttonItem:getChildByTag(k+100)
            --     -- btnLabel=tolua.cast(btnLabel,"CCLabelTTF")
            --     local btnLabel=GetTTFLabelWrap(getlocal(self.mainUIBTNTb[v].btnLb),btnTextSize,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            --     btnLabel:setPosition(ccp(buttonItem:getContentSize().width/2,0))
            --     buttonItem:addChild(btnLabel)

            --     local pIconX = 65+((k-1)%4)*150
            --     local pIconY = cellHeight - (math.floor((k-1)/4))*150-100

            --     local buttonMenu=CCMenu:createWithItem(buttonItem);
            --     buttonMenu:setTouchPriority(-(self.layerNum-1)*20-3)
            --     -- buttonMenu:setPosition(ccp(90+110*(width-1),cellHeight-100-math.ceil(k/2)*110))
            --     -- if v=="b7" then
            --     --     pIconX = 65
            --     --     pIconY = cellHeight-100
            --     -- end
            --     buttonMenu:setPosition(ccp(pIconX,pIconY))
            --     cell:addChild(buttonMenu)

            --     -- btnLabel:setPosition(ccp(pIconX,pIconY-70))
            --     -- cell:addChild(btnLabel)

            --     -- self.buttonItems[tonumber(RemoveFirstChar(v))]=buttonItem
            --     -- self.buttonTab[tonumber(RemoveFirstChar(v))]=buttonMenu

            -- end
        end
        cell:autorelease()
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function settingsDialog:tick()
	--是否是游客登录，没有绑定账号
    self.m_showFriendTime=self.m_showFriendTime+1
	if G_getTankIsguest()=="1" then
		if self.buttonTab[1]~=nil and self.buttonTab[1]:isVisible()==true then
			self.buttonTab[1]:setVisible(false)
		end
		if self.buttonTab[7]~=nil and self.buttonTab[7]:isVisible()==false then
			self.buttonTab[7]:setVisible(true)
		end
	else
		if self.buttonTab[1]~=nil and self.buttonTab[1]:isVisible()==false then
			self.buttonTab[1]:setVisible(true)
		end
		if self.buttonTab[7]~=nil and self.buttonTab[7]:isVisible()==true then
			self.buttonTab[7]:setVisible(false)
		end
        if G_loginType==1 then --第三方账号登陆
                if self.buttonTab[1]~=nil then
                    self.buttonTab[1]:setVisible(false)
                end
                if self.buttonTab[7]~=nil then
                    self.buttonTab[7]:setVisible(true)
                end
                if G_curPlatName()~="9005001" and G_curPlatName()~="9005002" and G_curPlatName()~="9005047" and G_curPlatName()~="9004008" and G_curPlatName()~="9004014" and G_curPlatName()~="9004015" and G_curPlatName()~="9004028" then
                    if self.buttonItems[7]~=nil then
                        G_removeFlicker(self.buttonItems[7])
                        self.buttonItems[7]:setEnabled(false)
                    end
                end
        elseif G_loginType==2 and base.loginAccountType==0 then
                 if self.buttonItems[1]~=nil then
                        self.buttonItems[1]:setEnabled(false)
                        do
                            return
                        end
                 end
        end
        
	end
    
end


--G_isNeedLoginGooleF5
function settingsDialog:refresh()

  --self.bgLayer1:removeFromParentAndCleanup(true)
  self.buttonTab={}
  self.buttonItems={}
  self:updateShowBtn()
  if self.tv then
    self.tv:reloadData()
  end

end

function settingsDialog:dispose()
    local tmpTb={}
    tmpTb["action"]="settingWindowClose"
    tmpTb["parms"]={}
    local cjson=G_Json.encode(tmpTb)
    G_accessCPlusFunction(cjson)
	self.buttonTab=nil
    self.m_showFriendTime=300
    G_isNeedLoginGooleF5=nil
    self=nil

    G_rp("public/player/playerPhotoChange")
    G_rp("public/registerPic")
    if G_isGermony() then
        G_rp("movgade/movga_fansForum_Image", 1)
    end
end
