 loginScene={
    loginLayer,
    loginClickEnable=true,
    curServerName,
    labelLastLogin,  --显示的账号类型   推荐？已选？上次登陆
    labelSvrName,  --与显示账号对应的服务器名称
    isShowing=false,
    selectedSvr=false, --已选择服务器？
    loginSuccess=false,
    tickHandlerIndex=-1,
    serverTxtBg,  --选择服务器文字的背景
    aniMationSpTb={},--动画sp表
    loginPopup=false,
    showTime=0,
    acceptFlag=true,--默认接受游戏中存在PK玩法
}
--登陆游戏方法
function loginScene:loginGame()  --游客登陆按钮
  print("loginGame......")
     if platCfg.platCfgLoginSceneBtnType[G_curPlatName()]==8 or platCfg.platCfgLoginSceneBtnType[G_curPlatName()]==9 then --rayjoy账号系统
                    local tmpTb={}
                    tmpTb["action"]="quickLogin"
                    local cjson=G_Json.encode(tmpTb)
                    G_accessCPlusFunction(cjson)
                    base.loginAccountType=2
     end

     local function callBack(fn,data)

                local sData=G_Json.decode(tostring(data))
                --OBJDEF:decode(data)
                if sData.ret==-1 then
                                --用户名或密码不正确
                                socketHelper:receivedResponse(sData["cmd"],sData["rnum"])
                                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("bindUserLoginErr"),nil,4)
                                base:cancleWait()
                                base:cancleNetWait()
                                do
                                    return
                                end
                end 
                G_setTankIsguest("1")
                local ret=self:loginCallBack(fn,data,sData)
                if ret==false then
                     do
                        base:cancleWait()
                        base:cancleNetWait()
                        G_cancleLoginLoading()
                         return
                     end
                end
                
                local tmpTb={}
                tmpTb["action"]="gameLoginCallback"
                local cjson=G_Json.encode(tmpTb)
                G_accessCPlusFunction(cjson)
                self:showBindWhenLogin()
      end
      require "luascript/script/mainloading/mainloading"
      mainloading:login(self.curServerName,callBack,true)  --这两种情况都得是true,都得user.check
end

function loginScene:loginCallBack(fn,data,sData)
   print("loginCallBack......")
          self.loginSuccess=true
          CCUserDefault:sharedUserDefault():setStringForKey(G_local_lastLoginSvr,self.curServerName)
          require "luascript/script/game/newguid/otherGuideMgr"
 

          local ret,jsonD=base:checkServerData(data,false)

          -- 根据开关加载图片资源 2016版换皮所需优化
          self:requireLua()
          
          if ret==false then
              do
                 return false
              end
          end
          base.lastSelectedServer=self.curServerName  
          sceneGame = CCScene:create()
          G_cancleLoginLoading(); --取消登录loading
          CCDirector:sharedDirector():replaceScene(sceneGame)
          skillVoApi:init()
          technologyVoApi:init({0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0})
          base:formatPlayerData(sData)
          base.releaseLoadingImg=true  
          base:init()
          
          --登录的时候纪录最近登陆的服务器
        local recentLogin={}
        local rectLg
        for i=1,100 do
            rectLg=CCUserDefault:sharedUserDefault():getStringForKey(tostring(G_local_rectLoginSvr..i))
            if rectLg~="" then
                 local k1,k2=Split(rectLg,",")[1],Split(rectLg,",")[2]
                 --if serverCfg:checkServerValid(k1,k2) then  --当前有效的登陆过的服务器
                    table.insert(recentLogin,1,{k1=k1,k2=k2})
                 --end
            end
        end
        CCUserDefault:sharedUserDefault():setStringForKey(G_local_rectLoginSvr..(SizeOfTable(recentLogin)+1),self.curServerName)
        CCUserDefault:sharedUserDefault():flush()
        --登录的时候纪录最近登陆的服务器
          

          G_sendGerEvent("e8")

          statisticsHelper:onlineStatistics(true)

          G_sendGFdata()

        self:showNewGuide()

          
          
          if platCfg.platCfgLoginSceneBtnType[G_curPlatName()]==8 or platCfg.platCfgLoginSceneBtnType[G_curPlatName()]==9 then --rayjoy 账号系统
               if base.loginAccountType==0 then --fb
                    local tmpTb={}
                    tmpTb["action"]="facebookLoginCallback"
                    tmpTb["parms"]={}
                    tmpTb["parms"]["error"]="0"
                    tmpTb["parms"]["uid"]=jsonD.uid
                    tmpTb["parms"]["isNew"]=(base.serverTime-playerVoApi:getRegdate())<10 and 1 or 0
                    local cjson=G_Json.encode(tmpTb)
                    print("rayjoyFacebook登录成功",cjson)
                    G_accessCPlusFunction(cjson)

               elseif base.loginAccountType==1 then --rayjoy
                    local tmpTb={}
                    tmpTb["action"]="showLoginCallback"
                    tmpTb["parms"]={}
                    tmpTb["parms"]["error"]="0"
                    tmpTb["parms"]["uid"]=jsonD.uid
                    tmpTb["parms"]["isNew"]=(base.serverTime-playerVoApi:getRegdate())<10 and 1 or 0
                    local cjson=G_Json.encode(tmpTb)
                    print("rayjoy登录成功",cjson)
                    G_accessCPlusFunction(cjson)
                    
                    -------以下代码在rayjoy账号自动登录时使用
                    CCUserDefault:sharedUserDefault():setStringForKey("rayjoyAccountUname",base.tmpUserName)
                    CCUserDefault:sharedUserDefault():setStringForKey("rayjoyAccountPwd",base.tmpUserPassword)
                    G_saveHistoryAccount({base.tmpUserName, base.tmpUserPassword, base.serverTime})
                    CCUserDefault:sharedUserDefault():flush()
                    -------以上代码在rayjoy账号自动登录时使用

               elseif base.loginAccountType==2 then --游客
                    local tmpTb={}
                    tmpTb["action"]="quickLoginCallback"
                    tmpTb["parms"]={}
                    tmpTb["parms"]["error"]="0"
                    tmpTb["parms"]["uid"]=jsonD.uid
                     tmpTb["parms"]["isNew"]=(base.serverTime-playerVoApi:getRegdate())<10 and 1 or 0
                    local cjson=G_Json.encode(tmpTb)
                    print("visitor登录成功",cjson)
                    G_accessCPlusFunction(cjson)
               end
               -------以下代码在rayjoy账号自动登录时使用
               print("记录下是哪个",base.loginAccountType)
               CCUserDefault:sharedUserDefault():setStringForKey("rayjoyAccountLastLoginType",base.loginAccountType)--记录最后一次登录的账号类型
               CCUserDefault:sharedUserDefault():flush()
               -------以上代码在rayjoy账号自动登录时使用
          end

        if G_loginType == 3 then
            local tmpTb={}
            tmpTb["action"]="showLoginCallback"
            tmpTb["parms"]={}
            tmpTb["parms"]["error"]="0"
            tmpTb["parms"]["uid"]=jsonD.uid
            tmpTb["parms"]["isNew"]=(base.serverTime-playerVoApi:getRegdate())<10 and 1 or 0
            local cjson=G_Json.encode(tmpTb)
            print("rGame登录成功（北美）",cjson)
            G_accessCPlusFunction(cjson)

            if G_checkPlatIsUs() then
                -- 北美rgame登录成功 不需要再显示绑定界面
                playerVoApi:setRebindStatus("bind")
            end
            
            G_saveHistoryAccount({base.tmpUserName, base.tmpUserPassword, base.serverTime})
        end

          --CCTextureCache:sharedTextureCache():removeTextureForKeyForce("scene/lodingxin.jpg")
          --CCTextureCache:sharedTextureCache():dumpCachedTextureInfo()
          require "luascript/script/game/gamemodel/push/pushController"
          --pushController:init()
          global.exitForAndroidFlag=0
          self:close()
          return true
end

-- 新手引导第三版 by liupengbo 2021.5.20
function loginScene:showNewGuide()
    local function endCallBack()
        -- 显示主UI
        mainUI:showUI()
        -- 塔防开关开了，塔防引导开关也开了，引导还没结束，优先塔防引导
        if TDSelectChapterVoApi:isOpen() and TDGuideMgr:isOver()==false and G_checkSwitchOpen("chapterTaskTD")==false then
            sceneController:changeSceneByIndex(0)
            TDGuideMgr:check()
        else
            if playerVoApi:getTutorial()<10  then --是否是新手引导
                newGuidMgr.isGuiding=true
                sceneController:changeSceneByIndex(0)

                -- 隐藏右上角快捷图标
                if mainUiQuickBtn then
                    mainUiQuickBtn:hideAllBtn()
                end
                
                local stepNum=playerVoApi:getTutorial()
                newGuidMgr:setCurTask(stepNum)
                
                local tmpTb={}
                tmpTb["action"]="newPlayerGuidStart"
                local cjson=G_Json.encode(tmpTb)
                content=G_accessCPlusFunction(cjson)
            else
                sceneController:changeSceneByIndex(0)
            end
        end

        if newGuidMgr:isNewGuiding() ~= true then
            PlayBackGroundEffect(audioCfg.backGround)
        end

        if G_curPlatName()=="15" and newGuidMgr:isNewGuiding()==false then
            local tmpTb={}
            tmpTb["action"]="firstGetUserName"
            local cjson=G_Json.encode(tmpTb)
            G_accessCPlusFunction(cjson)
        end
    end
    if playerVoApi:getTutorial() > 0 or TDGuideMgr:isOver() == true then
        endCallBack()
    else
        -- 是否关闭新手脚本动画
        if G_checkSwitchOpen("scriptActionClose") ~= true then
            -- 新手假动画 + CG
            require "luascript/script/game/newguid/scriptActionMgr"
            scriptActionMgr:showNewAction(endCallBack)
        else
            endCallBack()
        end
    end
end

--弹出账号设置板子
function loginScene:showAccountSettings()
    PlayEffect(audioCfg.mouseClick)
    local function touch()
    
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bgSp=LuaCCSprite:createWithFileName("scene/lodingxin.jpg",touch);
    bgSp:setIsSallow(true)
    bgSp:setTouchPriority(-22)
    bgSp:setOpacity(0)--可以看到下面的动画
    --local bgSp=CCSprite:create("scene/lodingxin.jpg");
     CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setPosition(getCenterPoint(bgSp))
    self.loginLayer:addChild(bgSp,3)
    --bgSp:setTouchPriority(-21);
    local function tmpFunc()
    
    end
    
    local bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("PhotoSelectPanel.png",CCRect(312, 146, 1, 1),tmpFunc)
    bgLayer:setIsSallow(true)
    bgLayer:setTouchPriority(-21)
    local rect=CCSizeMake(640,630)
    bgLayer:setContentSize(rect)
    bgLayer:ignoreAnchorPointForPosition(false)
    bgLayer:setAnchorPoint(CCPointMake(0.5,0.5))
    bgLayer:setPosition(CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    --关闭设置账号面板
    local function close()
        PlayEffect(audioCfg.mouseClick) 
        base.tmpUserName=""
        base.tmpUserPassword=""
        bgSp:removeFromParentAndCleanup(true)
     end
     G_ap("start_use_img/start_use_img")
    local closeBtnItem = GetButtonItem6("loginSceneCloseNew.png",close)
    closeBtnItem:setAnchorPoint(ccp(1,1))
    closeBtnItem:setPosition(G_getW(bgLayer)-20, G_getH(bgLayer)-20)     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-24)
    closeBtn:setPosition(0,0)
    bgLayer:addChild(closeBtn)
    bgSp:addChild(bgLayer)
    
    local titleLb=GetTTFLabel(getlocal("accountSetting"),40)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(bgLayer:getContentSize().width/2,bgLayer:getContentSize().height-titleLb:getContentSize().height/2-100))
    bgLayer:addChild(titleLb)
    
    local function tthandler()
    
    end
    local function callBackUserNameHandler(fn,eB,str,type)
       if str~=nil then
           base.tmpUserName=str
           print("更新了用户名",str)
        end            
    end
    
    local function callBackPassWordHandler(fn,eB,str,type)
            
           if str~=nil then
                base.tmpUserPassword=str
                print("更新了密码",str)
           end
    end
    
    local rayjoyUname=""
    local rayjoyPwd=""
    if G_loginType==2 and (G_curPlatName()=="20" or G_curPlatName()=="androidjapan" or G_curPlatName()=="31" or platCfg.platCfgRecordUserAccount[G_curPlatName()]~=nil) then

         rayjoyUname=CCUserDefault:sharedUserDefault():getStringForKey("rayjoyAccountUname")
         rayjoyPwd=CCUserDefault:sharedUserDefault():getStringForKey("rayjoyAccountPwd")

         base.tmpUserName=rayjoyUname
         base.tmpUserPassword=rayjoyPwd
    end
    if G_loginType == 3 then
        rayjoyUname, rayjoyPwd = G_rGameLocalAccountGet()

        if rayjoyUname == nil or rayjoyUname == "" then
            local bindList = G_getHistoryAccount()
            if bindList and bindList[1] then
                rayjoyUname = bindList[1][1]
                rayjoyPwd = bindList[1][2]
            end
        end

        base.tmpUserName=rayjoyUname
        base.tmpUserPassword=rayjoyPwd
    end
    local accountBox=LuaCCScale9Sprite:createWithSpriteFrameName("inputNameBg.png",CCRect(70,35,1,1),tthandler)
    accountBox:setContentSize(CCSize(400,80))
    accountBox:setPosition(ccp(360,G_getH(bgLayer)-230))
    bgLayer:addChild(accountBox)

    local ebFlag = true
    
    local targetBoxLabel=GetTTFLabel(rayjoyUname,30)
    targetBoxLabel:setAnchorPoint(ccp(0,0.5))
    targetBoxLabel:setPosition(ccp(10,accountBox:getContentSize().height/2))
    local customEditAccountBox=customEditBoxForShip:new()
    local length=30
    local unameEditBox = customEditAccountBox:init(accountBox,targetBoxLabel,"inputNameBg.png",nil,-22,length,callBackUserNameHandler,nil,nil,nil,nil,nil,nil,nil,nil,ebFlag)
    
    
    local passwordBox=LuaCCScale9Sprite:createWithSpriteFrameName("inputNameBg.png",CCRect(70,35,1,1),tthandler)
    passwordBox:setContentSize(CCSize(400,80))
    passwordBox:setPosition(ccp(360,G_getH(bgLayer)-330))
    bgLayer:addChild(passwordBox)
    
    local targetBoxPasswordLabel=GetTTFLabel(rayjoyPwd,30)
    targetBoxPasswordLabel:setAnchorPoint(ccp(0,0.5))
    targetBoxPasswordLabel:setPosition(ccp(10,passwordBox:getContentSize().height/2))
    local customEditPasswordBox=customEditBoxForShip:new()
    local length=12
    local pwdEditBox = customEditPasswordBox:init(passwordBox,targetBoxPasswordLabel,"inputNameBg.png",nil,-22,length,callBackPassWordHandler,CCEditBox.kEditBoxInputFlagPassword,nil,nil,nil,nil,nil,nil,nil,ebFlag,true)
    pwdEditBox:setText(rayjoyPwd)

    -- 显示历史账号的下拉箭头
    local accountList = G_getHistoryAccount()
    if accountList and SizeOfTable(accountList) > 0 then
        local listArrowBtn = GetButtonItem("comboBox_flag.png", "comboBox_flag.png", "comboBox_flag.png", function()
            local boxPos = accountBox:getParent():convertToWorldSpace(ccp(accountBox:getPositionX() + accountBox:getContentSize().width / 2-15, accountBox:getPositionY() - accountBox:getContentSize().height / 2-5))
            self:showHistoryAccount(accountBox:getContentSize().width-30, boxPos, function(accountData)
                if type(accountData) == "table" then
                    rayjoyUname = accountData[1]
                    rayjoyPwd = accountData[2]
                    targetBoxLabel:setString(rayjoyUname)
                    targetBoxPasswordLabel:setString(rayjoyPwd)
                    unameEditBox:setText(rayjoyUname)
                    pwdEditBox:setText(rayjoyPwd)
                    customEditPasswordBox.flagPwd = true
                    base.tmpUserName = rayjoyUname
                    base.tmpUserPassword = rayjoyPwd
                end
            end)
        end)
        local listArrowMenu = CCMenu:createWithItem(listArrowBtn)
        listArrowMenu:setPosition(0, 0)
        listArrowMenu:setTouchPriority(-24)
        bgLayer:addChild(listArrowMenu, 3)
        listArrowBtn:setScale(1.1)
        listArrowBtn:setPosition(accountBox:getPositionX() + accountBox:getContentSize().width / 2 - listArrowBtn:getContentSize().width / 2 - 12, accountBox:getPositionY())
        -- self.accHistoryBtn = listArrowBtn
        -- self.accHistoryMenu = listArrowMenu
    end
    
    local nameLb=GetTTFLabel(getlocal("loginScene_account"),G_getLS(33,26))
    nameLb:setPosition(ccp(80,G_getH(bgLayer)-230))
    bgLayer:addChild(nameLb)
    
    local passwordLb=GetTTFLabel(getlocal("loginScene_password"),G_getLS(33,26))
    passwordLb:setPosition(ccp(80,G_getH(bgLayer)-330))
    bgLayer:addChild(passwordLb)
    
    local function loginGame() --输入用户名密码登陆
        if G_loginType == 3 then
            self:loginByRGameAccount()
            do return end
        end
              PlayEffect(audioCfg.mouseClick)

              if  platCfg.platCfgLoginSceneBtnType[G_curPlatName()]==8 or platCfg.platCfgLoginSceneBtnType[G_curPlatName()]==9 then --rayjoy 账号系统
                     base.loginAccountType=1
                     --PlatformManage:shared():showLogin()
              end
              self:loginByPlatAccout("","",true)

    end

    local loginItem=GetButtonItem("loading_btn.png","loading_btn_down.png","loading_btn.png",loginGame,nil,getlocal("idLoginTitle"),30)
    local loginMenu=CCMenu:createWithItem(loginItem);
    loginMenu:setPosition(ccp(320-150,G_getH(bgLayer)-530))
    loginMenu:setTouchPriority(-22);
    bgLayer:addChild(loginMenu)
    
    local function guestLogin() --游客登录
        G_setGuestLogin()
        if G_loginType == 3 then
            base.tmpUserName = G_getTankUserName()
            base.tmpUserPassword = G_getTankUserPassWord()
            self:loginByRGameAccount()
            do return end
        end
        --清空输入的用户名 密码
        base.tmpUserName=""
        base.tmpUserPassword=""
        require "luascript/script/mainloading/mainloading"
        mainloading.needRequestCheck=true  --需要user.check
        close()
        loginScene:loginGame()
    end
    

        local loginItemVisitor=GetButtonItem("loading_btn.png","loading_btn_down.png","loading_btn.png",guestLogin,nil,getlocal("gustItmeTTF"),30)
        local loginMenuVisitor=CCMenu:createWithItem(loginItemVisitor);
        loginMenuVisitor:setPosition(ccp(320+150,G_getH(bgLayer)-530))
        loginMenuVisitor:setTouchPriority(-22);
        bgLayer:addChild(loginMenuVisitor)

    if G_getCurChoseLanguage()=="cn" and G_curPlatName()~="9008001" and G_curPlatName()~="9008002" and G_curPlatName()~="9015001" and G_curPlatName()~="9015002" and G_curPlatName()~="9015002" then
          loginMenu:setPosition(ccp(loginMenu:getPositionX(),loginMenu:getPositionY() + 10))
          loginMenuVisitor:setPosition(ccp(loginMenuVisitor:getPositionX(),loginMenuVisitor:getPositionY() + 10))
    end

    if (G_checkPlatIsUs() == true or G_checkPlatIsRussia() == true) and G_loginType == 3 then
        loginMenuVisitor:removeFromParentAndCleanup(true)
        loginMenu:setPositionX(320)
    end

    -- if G_checkPlatIsUs() == true and G_loginType == 3 then

    --     loginMenu:setPositionY(G_getH(bgLayer)-500)
    --     loginMenuVisitor:setPositionY(G_getH(bgLayer)-500)

    --     local function otherLoginHandler(tag)
    --         if not G_checkClickEnable() then
    --             do return end
    --         else
    --             base.setWaitTime = G_getCurDeviceMillTime()
    --         end
    --         PlayEffect(audioCfg.mouseClick)
    --         G_rGameRebind(tag)
    --     end
    --     local fbItem = G_addBtn(bgLayer, 2, ccp(0,0), nil, "loginBtn_facebook.png", "loginBtn_facebook.png", otherLoginHandler, {tag=4, touchNum=6, childNum=3})
    --     fbItem:setAnchorPoint(ccp(0.5,0.5))
    --     fbItem:setPosition(G_getW(bgLayer)/2-100,G_getH(bgLayer)-610)
    --     local googleItem = G_addBtn(bgLayer, 2, ccp(0,0), nil, "loginBtn_google.png", "loginBtn_google.png", otherLoginHandler, {tag=5, touchNum=6, childNum=3})
    --     googleItem:setAnchorPoint(ccp(0.5,0.5))
    --     googleItem:setPosition(G_getW(bgLayer)/2+100,G_getPy(fbItem))
    --     if G_isIOS() == true then
    --         fbItem:setPositionX(G_getW(bgLayer)/2-180)
    --         googleItem:setPositionX(G_getW(bgLayer)/2)
    --         local appleItem = G_addBtn(bgLayer, 2, ccp(0,0), nil, "loginBtn_apple.png", "loginBtn_apple.png", otherLoginHandler, {tag=6, touchNum=6, childNum=3})
    --         appleItem:setAnchorPoint(ccp(0.5,0.5))
    --         appleItem:setPosition(G_getW(bgLayer)/2+180,G_getPy(fbItem))
    --     end
    -- end
end

function loginScene:loginByPlatAccout(tid,tpwd,israyjoyAccount) --平台账号登录
       print("loginScene::tid:",tid,".tpwd:",tpwd)
        if self.acceptFlag == false then
          smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("loginTip_noAcceptPK"),28)
          do return end
        end
       if G_loginType==1 then --第三方平台账号登录
           base.tmpUserName=tid
           base.tmpUserPassword=tpwd
       end
       
       if G_loginType==2 and (base.loginAccountType==0 or base.loginAccountType==3) then --自有登录系统,facebook账号登录
           base.tmpUserName=tid
           base.tmpUserPassword=tpwd
       end

       if G_loginType==3 then
            G_rGameTmpPid=tid
            G_rGameTmpPwd=tpwd
       end

       if string.find(base.tmpUserName, ' ')~=nil or string.find(base.tmpUserPassword, ' ')~=nil then
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("blankCharacter"),true,6,G_ColorRed)
                    do 
                        return
                    end
       end
       if base.tmpUserName=="" then

        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("nameNullCharacter"),true,6,G_ColorRed)
        
        do
            return
        end
      end
      if base.tmpUserPassword=="" then
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("passwordNullCharacter"),true,6,G_ColorRed)
        
        do
            return
        end
      end

                if G_loginType==2 and base.loginAccountType==1 then --自有登录系统,rayjoy账号登录
                    if platCfg.platRayJoyAccountPrefix[G_curPlatName()]~=nil and platCfg.platRayJoyAccountPrefix[G_curPlatName()]["rj"]~=nil then
                        if string.find(base.tmpUserName,platCfg.platRayJoyAccountPrefix[G_curPlatName()]["rj"])~=nil then
                        else
                            base.tmpUserName=platCfg.platRayJoyAccountPrefix[G_curPlatName()]["rj"]..base.tmpUserName
                        end
                    end
                elseif G_loginType==2 and base.loginAccountType==0 then
                    --[[if platCfg.platRayJoyAccountPrefix[G_curPlatName()]~=nil then
                        base.tmpUserName=platCfg.platRayJoyAccountPrefix[G_curPlatName()]["fb"]..base.tmpUserName
                    end--]]
                end

              local function callBack(fn,data)
                        --local sData=OBJDEF:decode(data)
                        local result,sData=base:checkServerData(data,false)

                        if sData.ret==-1 then
                                --用户名或密码不正确
                                G_cancleLoginLoading()
                                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("bindUserLoginErr"),nil,4)
                                base:cancleWait()
                                base:cancleNetWait()
                                do
                                    return
                                end
                        end 

                        self:loginCallBack(fn,data,sData)
                        if sData.ret~=-1 then
                            if (G_curPlatName()=="9006001" or G_curPlatName()=="9006002")  and  G_loginType==1 and G_loginAccountType==1 then --第三方平台账号登录
                            else
                                G_setLocalTankUserName(base.tmpUserName)
                                G_setLocalTankPwd(base.tmpUserPassword)
                            end

                             G_setTankIsguest("0")
                             base.tmpUserName=""
                             base.tmpUserPassword=""
                             self:showBindWhenLogin()
                        end


                         local tmpTb={}
                        tmpTb["action"]="gameLoginCallback"
                        local cjson=G_Json.encode(tmpTb)
                        G_accessCPlusFunction(cjson)
                        
                          --show float ball
                        local tmpTb={}
                        tmpTb["action"]="showFloatBall"
                        tmpTb["parms"]={}
                        local cjson=G_Json.encode(tmpTb)
                        G_accessCPlusFunction(cjson)
                        --end show float ball

                        
              end
              require "luascript/script/mainloading/mainloading"
              mainloading:login(self.curServerName,callBack,true)
    
end


function loginScene:showLoginScene(isAccount)
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("scene/loadingImage/loadingImage.plist")
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("scene/loadingImage/loadingImage2.plist")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  
  print("showLoginScene......")
    if G_curPlatName()~="0" and G_curPlatName()~="9005001" and G_curPlatName()~="9005002" and G_curPlatName()~="9005047" then
        G_judgeEncryption()
    end
    if G_isSendAchievementToGoogleNew() then
        require "luascript/script/game/newguid/achievements"
        achievements:clearAll()
    end
    
    self.showTime=0


    
    if platCfg.platOgg[G_curPlatName()]~=nil then
        audioCfg=audioCfgKo
    end
    require "luascript/script/config/language/languageManager"
    languageManager:init()
    self.loginSuccess=false
    self.isShowing=true
    local loginGameScene = CCScene:create()
    sceneGame=loginGameScene
    CCDirector:sharedDirector():replaceScene(loginGameScene)
    self.loginLayer=CCLayer:create()
    loginGameScene:addChild(self.loginLayer)
         CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    
    for i=1,8 do
        local timeZero=os.time({year=os.date("*t").year, month=os.date("*t").month, day=os.date("*t").day, hour=0,min=0,sec=0,isdst=false})
        local time=os.time()
        local time1=timeZero+3600*12+24*3600*(i-1)
        local time2=time1-time
        G_cancelPush("s"..i..G_timeTag,G_timeTag)
        if time2>0 then
            G_pushMessage(getlocal("push_tip_1"),time2,"s"..i..G_timeTag,G_timeTag)
        end
        
        local time3=timeZero+3600*18+24*3600*(i-1)
        local time4=time3-time
        G_cancelPush("s"..i..G_timeTag2,G_timeTag2)
        if time4>0 then
            G_pushMessage(getlocal("push_tip_2"),time4,"s"..i..G_timeTag2,G_timeTag2)
        end

        if base.boatRaceSwitch==1 then

            local time5=timeZero + 24*3600*(i-1) + 3600*boatRaceCfg.main.pushTime[1][1] + 60*boatRaceCfg.main.pushTime[1][2]
            local time6=time5-time
            G_cancelPush("boatRace"..i..G_boatRaceStartTag1,G_boatRaceStartTag1)
            if time6>0 then
                G_pushMessage(getlocal("boatRace_pushTip"),time6,"boatRace"..i..G_boatRaceStartTag1,G_boatRaceStartTag1)
            end

            local time7=timeZero + 24*3600*(i-1) + 3600*boatRaceCfg.main.pushTime[2][1] + 60*boatRaceCfg.main.pushTime[2][2]
            local time8=time7-time
            G_cancelPush("boatRace"..i..G_boatRaceStartTag2,G_boatRaceStartTag2)
            if time8>0 then
                G_pushMessage(getlocal("boatRace_pushTip"),time8,"boatRace"..i..G_boatRaceStartTag2,G_boatRaceStartTag2)
            end
        end
    end
    

      
    
    --设置一个隐藏按钮可以转换是否变为测试包和正式包
    local turnCount=0
    local function turnTest()
        if CCUserDefault:sharedUserDefault():getIntegerForKey("test_turntest")==0 then
            turnCount=turnCount+1
            --print("turnCount",turnCount)
            if turnCount%10==0 then
                local function changeTest(type)
                    if type==2 then
                        require "luascript/script/game/scene/gamedialog/enterServerDialog"
                        local td=enterServerDialog:new(1,30,true)
                        local tbArr={}
                        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,"服务器",true,30)
                        sceneGame:addChild(dialog,30)
                    elseif type==1 then
                        --print("转换成功")
                        local buttonStr = "转换成功,退出游戏"
                        if G_getCurChoseLanguage()=="ar" then
                           buttonStr = "change success,please restart game"
                        end
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buttonStr,28)
                        turnCount=0
                        CCUserDefault:sharedUserDefault():setIntegerForKey("test_turntest",1)
                        CCUserDefault:sharedUserDefault():setIntegerForKey("test_luaversion",1)
                        CCUserDefault:sharedUserDefault():flush()
                    end



                end
                local buttonStr = "输入密码,版本号"
                if G_getCurChoseLanguage()=="ar" then
                   buttonStr = "please input password,current package version is "
                end
                require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
                allianceSmallDialog:showTurnTestDialog(changeTest,buttonStr..G_Version,20)
            end
        else
            
            local function turnYes()
                CCUserDefault:sharedUserDefault():setIntegerForKey("test_turntest",0)
                CCUserDefault:sharedUserDefault():setIntegerForKey("test_luaversion",1)
                CCUserDefault:sharedUserDefault():flush()
            end
            local buttonStr = "转换成正式包吗？确定之后需要退出游戏并杀掉游戏进程重进游戏"
            if G_getCurChoseLanguage()=="ar" then
               buttonStr = "do you want to change to live mode? please click confirm button and restart game"
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),turnYes,getlocal("dialog_title_prompt"),buttonStr,nil,20,kCCTextAlignmentCenter)
        end

    end
    local buttonStr = "变为正式包"
    if G_getCurChoseLanguage()=="ar" then
       buttonStr = "change to live mode"
    end

    local buttonTurnTest=GetButtonItem("loading_btn.png","loading_btn_down.png","loading_btn.png",turnTest,nil,buttonStr,25)
    buttonTurnTest:setAnchorPoint(ccp(0,1))
    local menuTurnTest=CCMenu:createWithItem(buttonTurnTest);
    local btnX=0
    if G_curPlatName()=="9002001" or G_curPlatName()=="9002002" or G_curPlatName()=="9002004" then
        btnX=G_VisibleSizeWidth-buttonTurnTest:getContentSize().width
    end
    menuTurnTest:setPosition(ccp(btnX,G_VisibleSizeHeight))
    menuTurnTest:setTouchPriority(-20);
    self.loginLayer:addChild(menuTurnTest,5)
    if CCUserDefault:sharedUserDefault():getIntegerForKey("test_turntest")==0 then
        buttonTurnTest:setOpacity(0)
    end

    
    --设置一个隐藏按钮可以转换是否变为测试包和正式包


    local bgSp
    -- if platCfg.newLoadingCfg[G_curPlatName()] ~= nil and G_Version and G_Version>=tonumber(platCfg.newLoadingCfg[G_curPlatName()]) then
    if G_getLoadingVersion() == 1 then
      bgSp=CCSprite:create("scene/lodingxin_black.jpg");
    else
      bgSp=CCSprite:create("scene/lodingxin.jpg");
    end
    
    local logoSpName= nil
      if platCfg.platCfgGameLogoSingleFile~=nil and platCfg.platCfgGameLogoSingleFile[G_curPlatName()]~=nil then
            
           logoSpName=platCfg.platCfgGameLogoSingleFile[G_curPlatName()][G_getCurChoseLanguage()]
        else
            logoSpName=platCfg.platCfgGameLogo[G_curPlatName()][G_getCurChoseLanguage()]
        end

    self.logoSp=nil

    if platCfg.platCfgGameLogoSingleFile~=nil and platCfg.platCfgGameLogoSingleFile[G_curPlatName()]~=nil then

           self.logoSp=CCSprite:create("scene/logoImage/"..logoSpName)
        else
           self.logoSp=CCSprite:createWithSpriteFrameName(logoSpName~=nil and logoSpName or "Logo.png")
        end

    

    

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    if G_isKakao()==true then
      local koIcon=CCSprite:create("koimage/koIcon.png");
      koIcon:setPosition(loginGameScene:getContentSize().width,loginGameScene:getContentSize().height)
      koIcon:setAnchorPoint(ccp(1,1))
      koIcon:setScale(0.4)
      loginGameScene:addChild(koIcon,5)
    end

    local pointCenter=getCenterPoint(loginGameScene)
    bgSp:setAnchorPoint(ccp(0.5,0.5))
    bgSp:setPosition(pointCenter)
    bgSp:setTag(11)
    self.loginLayer:addChild(bgSp)
    
    self.logoSp:setPosition(ccp(pointCenter.x,G_VisibleSize.height - 150))
    self.logoSp:setScale(0.8)
    self.loginLayer:addChild(self.logoSp)
	
  	for k,v in pairs(G_GameSettings) do
  	    if CCUserDefault:sharedUserDefault():getIntegerForKey(v)==0 then
  	        CCUserDefault:sharedUserDefault():setIntegerForKey(v,2)
  	        CCUserDefault:sharedUserDefault():flush()
  	    end
  	end
    local temHight=90;

    local pkSelectedSp,pkSelectBtn,acceptPKtip
    if G_getCurChoseLanguage()=="cn" and G_curPlatName()~="9008001" and G_curPlatName()~="9008002" and G_curPlatName()~="9015001" and G_curPlatName()~="9015002" and G_curPlatName()~="9015002" then
      temHight = 50
      -- 选中状态(图片放在new_online_reward.plist中)
      pkSelectedSp=CCSprite:createWithSpriteFrameName("loginPkBoxIcon.png")
      pkSelectedSp:setAnchorPoint(ccp(0.5,0.5))
      pkSelectedSp:setPosition(210,100)
      self.loginLayer:addChild(pkSelectedSp,81)

      local function touch(tag,object)
        if self.acceptFlag == true then
           self.acceptFlag = false
           pkSelectedSp:setVisible(false)
        else
            self.acceptFlag = true
            pkSelectedSp:setVisible(true)
        end
      end

      local pkSelectItem = GetButtonItem("loginPkBox.png","loginPkBox.png","loginPkBox.png",touch,5,nil)
      pkSelectItem:setAnchorPoint(ccp(0.5,0.5))
      pkSelectBtn=CCMenu:createWithItem(pkSelectItem)
      pkSelectBtn:setTouchPriority(-3)
      pkSelectBtn:setPosition(210,100)
      self.loginLayer:addChild(pkSelectBtn,80)

      acceptPKtip = GetTTFLabelWrap(getlocal("loginTip_acceptPK"),20,CCSizeMake(300, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)--CCLabelTTF:create(healthGameTxt1..healthGameTxt2,"Helvetica",20)
      self.loginLayer:addChild(acceptPKtip,82)
      acceptPKtip:setAnchorPoint(ccp(0,0.5))
      acceptPKtip:setPosition(ccp(230,100))
    end
	
    local function loginGame()

        if G_checkCanLogin() == false then
            do return end
        end

        G_sendGerEvent("e7")
        PlayEffect(audioCfg.mouseClick)
        if self.acceptFlag == false then
          smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("loginTip_noAcceptPK"),28)
          do return end
        end
        G_showLoginLoading()
        G_loginAccountType=2
        base.tmpUserName=""
        base.tmpUserPassword=""

        local loginSceneBtnType=1
        if platCfg.platCfgLoginSceneBtnType[G_curPlatName()]~=nil then
             loginSceneBtnType=platCfg.platCfgLoginSceneBtnType[G_curPlatName()]
        end
        if loginSceneBtnType==4 or loginSceneBtnType==5 then
             FBSdkHelper:exitLogin()
        end
        
        if loginSceneBtnType==7 then --昆仑北美 一键试玩
            local tmpTb={}
            tmpTb["action"]="loginForKunLunBeiMei"
            tmpTb["parms"]={}
            tmpTb["parms"]["type"]=3
            local cjson=G_Json.encode(tmpTb)
            G_accessCPlusFunction(cjson)
            do
                return
            end
        end

        if loginSceneBtnType==1 then
                if PlatformManage~=nil then
                     if HttpRequestHelper~=nil and HttpRequestHelper.sendTmpStatisticData~=nil then
                            HttpRequestHelper:sendTmpStatisticData("4")
                     end
                     G_showLoginLoading(10,false)
                     --PlatformManage:shared():showLogin()
                        local tmpTb={}
                        tmpTb["action"]="quickLogin"
                        local cjson=G_Json.encode(tmpTb)
                        G_accessCPlusFunction(cjson)
                     do
                            return
                     end
                end
        end
        G_setGuestLogin()
        self:loginGame()
    end
    
    local function loginGamePlat()
        if G_checkCanLogin() == false then
            do return end
        end
      G_sendGerEvent("e7")
        PlayEffect(audioCfg.mouseClick)
        if self.acceptFlag == false then
          smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("loginTip_noAcceptPK"),28)
          do return end
        end
        G_loginAccountType=1
        if G_loginType==1 or G_loginType==3 then --第三方账号登录
                G_showLoginLoading(10)
                local loginSceneBtnType=1
                if platCfg.platCfgLoginSceneBtnType[G_curPlatName()]~=nil then
                    loginSceneBtnType=platCfg.platCfgLoginSceneBtnType[G_curPlatName()]
                end
                if loginSceneBtnType==4 or loginSceneBtnType==5 then
                    FBSdkHelper:loginWithFaceBook()
                elseif loginSceneBtnType==1 or loginSceneBtnType==2 or loginSceneBtnType==3 then
                    G_showLoginLoading(10,false)
                    if G_curPlatName()=="9002001" or G_curPlatName()=="9002002" or G_curPlatName()=="9002004" then
                        self:setToolBarStatus(true)
                    end

                    local function httpCallBack(flag)
                        if flag == true then
                            deviceHelper:luaPrint("\n使用rGame登录\n"..base.serverTime)
                            G_cancleLoginLoading()
                            G_loginType = 3 -- rgame最新登录接口，无界面，走customAction
                            self:showAccountSettings()
                        else
                            PlatformManage:shared():showLogin()
                            self.showTime=1
                            print("loginGamePlat...........",self.showTime)
                        end
                    end

                    if G_checkPlatIsUs() == true then
                        deviceHelper:luaPrint("\n请求北美rGame登录开关\n")
                        G_checkRgameSdkSwitch(httpCallBack)
                    else
                        httpCallBack(false)
                    end
                elseif loginSceneBtnType==7 then --昆仑北美 facebook登录 
                                 local tmpTb={}
                                tmpTb["action"]="loginForKunLunBeiMei"
                                tmpTb["parms"]={}
                                tmpTb["parms"]["type"]=1
                                local cjson=G_Json.encode(tmpTb)
                                G_accessCPlusFunction(cjson)
                end
        elseif G_loginType==2 then --rayjoy账号体系中的facebook登录
                  base.loginAccountType=0
                  local tmpTb={}
                  tmpTb["action"]="facebookLogin"
                  local cjson=G_Json.encode(tmpTb)
                  G_accessCPlusFunction(cjson)
        end
    end
    
    local function loginGameSdkPlat()
        if G_checkCanLogin() == false then
            do return end
        end
      G_sendGerEvent("e7")
      if self.acceptFlag == false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("loginTip_noAcceptPK"),28)
        do return end
      end

             local loginSceneBtnType=1
                if platCfg.platCfgLoginSceneBtnType[G_curPlatName()]~=nil then
                    loginSceneBtnType=platCfg.platCfgLoginSceneBtnType[G_curPlatName()]
                end
             if loginSceneBtnType~=8 and loginSceneBtnType~=9 then
                G_showLoginLoading(10)
             end
             if loginSceneBtnType==7 then  --昆仑北美 其他方式登录
                                local tmpTb={}
                                tmpTb["action"]="loginForKunLunBeiMei"
                                tmpTb["parms"]={}
                                tmpTb["parms"]["type"]=2
                                local cjson=G_Json.encode(tmpTb)
                                G_accessCPlusFunction(cjson)
             elseif loginSceneBtnType==8 or loginSceneBtnType==9  then
                    self:showAccountSettings()
             end

    
    end

    
    --主登陆界面 登陆按钮
    --FB登录\绑定的账号登录

    --******************以下是新修改的登录按钮***************
    local loginSceneBtnType=2
    if platCfg.platCfgLoginSceneBtnType[G_curPlatName()]~=nil then
        loginSceneBtnType=platCfg.platCfgLoginSceneBtnType[G_curPlatName()]
    end
    
    local loginItemPlat,loginMenuPlat
    if loginSceneBtnType==1 or loginSceneBtnType==2 or loginSceneBtnType==3   then --使用sdk账号
        if G_curPlatName()=="androidtencently" or G_curPlatName()=="androidtencentyxb"  then --腾讯包换成qq登录
            loginItemPlat=GetButtonItem2("public/qq_btn.png","public/qq_btn_down.png","public/qq_btn.png",loginGamePlat,nil,"QQ登录",25,101)
        else
          loginItemPlat=GetButtonItem("loading_btn.png","loading_btn_down.png","loading_btn.png",loginGamePlat,nil,getlocal("platIDLoginGame"),25,101)
        end
    elseif loginSceneBtnType==4 or loginSceneBtnType==5 or loginSceneBtnType==7 or loginSceneBtnType==8 then --直接使用facebook账号登录按钮
      loginItemPlat=GetButtonItem("BtnFacebook.png","BtnFacebookDown.png","BtnFacebook.png",loginGamePlat,nil,getlocal("platIDLoginGame"),25,101)
    end
    
    if loginItemPlat then
      loginMenuPlat=CCMenu:createWithItem(loginItemPlat);
      loginMenuPlat:setPosition(ccp(320,350-temHight))
      loginMenuPlat:setTouchPriority(-2);
      if G_curPlatName()~="testServer" then
          self.loginLayer:addChild(loginMenuPlat)
      end
      if G_getCurChoseLanguage()=="cn" and G_curPlatName()~="9008001" and G_curPlatName()~="9008002" and G_curPlatName()~="9015001" and G_curPlatName()~="9015002" and G_curPlatName()~="9015002" then
            loginMenuPlat:setPosition(ccp(loginMenuPlat:getPositionX(),loginMenuPlat:getPositionY()+10))
      end

      table.insert(self.aniMationSpTb,loginMenuPlat)
    end


    G_sendGerEvent("e6")

    
    --=========以下是针对loginSceneBtnType＝7 的登录界面做的特殊处理==========
    if loginSceneBtnType==7 then
        if loginMenuPlat then
          loginMenuPlat:setPosition(ccp(320,350-temHight+70))
        end


        local loginMenuSdkItem=GetButtonItem("loading_btn.png","loading_btn_down.png","loading_btn.png",loginGameSdkPlat,nil,getlocal("loginTypeQiTaFangShi"),25)
        
        local loginMenuSdkMenu=CCMenu:createWithItem(loginMenuSdkItem);
        loginMenuSdkMenu:setPosition(ccp(320,350-temHight-15))
        loginMenuSdkMenu:setTouchPriority(-2);
        if G_curPlatName()~="testServer" then
            self.loginLayer:addChild(loginMenuSdkMenu)
        end
        table.insert(self.aniMationSpTb,loginMenuSdkMenu)

    end
    --=========以上是针对loginSceneBtnType＝7 的登录界面做的特殊处理====================
    
    --=========以下针对自定义账号loginSceneBtnType=8 or loginSceneBtnType=9 的界面(rayjoy账号按钮)做的特殊处理=========
    if loginSceneBtnType==8 or loginSceneBtnType==9 then
        if loginMenuPlat then
          if G_curPlatName()=="androidjapan" then
              loginMenuPlat:setPosition(ccp(3200,350-temHight+70))
          else
              loginMenuPlat:setPosition(ccp(320,350-temHight+70))
          end
        end
        
        local loginMenuSdkItem=GetButtonItem("loading_btn.png","loading_btn_down.png","loading_btn.png",loginGameSdkPlat,nil,getlocal("platIDLoginGame"),25)
        
        local loginMenuSdkMenu=CCMenu:createWithItem(loginMenuSdkItem);
        loginMenuSdkMenu:setPosition(ccp(320,350-temHight-15))
        loginMenuSdkMenu:setTouchPriority(-2);
        if G_curPlatName()~="testServer" then
            self.loginLayer:addChild(loginMenuSdkMenu)
        end
        if G_getCurChoseLanguage()=="cn" and G_curPlatName()~="9008001" and G_curPlatName()~="9008002" and G_curPlatName()~="9015001" and G_curPlatName()~="9015002" and G_curPlatName()~="9015002" then
              loginMenuSdkMenu:setPosition(ccp(loginMenuSdkMenu:getPositionX(),loginMenuSdkMenu:getPositionY()+10))
        end
        table.insert(self.aniMationSpTb,loginMenuSdkMenu)

    end


    
    --=========以上针对自定义账号loginSceneBtnType=8 or loginSceneBtnType=9 的界面做的特殊处理=========




    
    ---=========以下是快速登录(游客)按钮========
    -- local temHight=90
    if loginSceneBtnType==1 or loginSceneBtnType==3 or loginSceneBtnType==4 or loginSceneBtnType==6  or loginSceneBtnType==7 or loginSceneBtnType==8 or loginSceneBtnType==9 then
        
        local dlWZ=getlocal("gustItmeTTF")
        
        if loginSceneBtnType==7 then
            dlWZ=getlocal("loginTypeYiJianDengLu")
        end
        local loginItem
        if G_curPlatName()=="androidtencently" or G_curPlatName()=="androidtencentyxb" then --腾讯包换成微信登录
           loginItem=GetButtonItem2("public/wx_btn.png","public/wx_btn_down.png","public/wx_btn.png",loginGame,nil,"微信登录",25)
        else

          loginItem=GetButtonItem("loading_btn.png","loading_btn_down.png","loading_btn.png",loginGame,nil,dlWZ,25)
        end
        local loginMenu=CCMenu:createWithItem(loginItem);
        loginMenu:setPosition(ccp(320,250-temHight))
        loginMenu:setTouchPriority(-2);
        self.loginLayer:addChild(loginMenu)
        table.insert(self.aniMationSpTb,loginMenu)
        if G_getCurChoseLanguage()=="cn" and G_curPlatName()~="9008001" and G_curPlatName()~="9008002" and G_curPlatName()~="9015001" and G_curPlatName()~="9015002" and G_curPlatName()~="9015002" then
              loginMenu:setPosition(ccp(loginMenu:getPositionX(),loginMenu:getPositionY() + 10))
        end

    end

    if loginMenuPlat and (loginSceneBtnType==2 or loginSceneBtnType==5) then
        loginMenuPlat:setPosition(ccp(320,250-temHight))
    end

    --************************************************
    local lastLoginSvr=CCUserDefault:sharedUserDefault():getStringForKey(tostring(G_local_lastLoginSvr))
    local loginInfo
    if self.selectedSvr==true then
         loginInfo=getlocal("choicedServer")   
    elseif lastLoginSvr=="" then
         loginInfo=getlocal("bestServer")
    else
         
         local curArea=Split(lastLoginSvr,",")[1]
         local curAreaServer=Split(lastLoginSvr,",")[2]
         
         if serverCfg:checkServerValid(curArea,curAreaServer)==false then
            loginInfo=getlocal("bestServer")
         else
            loginInfo=getlocal("lastServer")
         end
    end

    if self.selectedSvr==true then
        
    elseif lastLoginSvr=="" then
        self.curServerName=serverCfg:getBestServer(G_country)
    else
        local curArea=Split(lastLoginSvr,",")[1]
        local curAreaServer=Split(lastLoginSvr,",")[2]
        if serverCfg:checkServerValid(curArea,curAreaServer)==false then
            self.curServerName=serverCfg:getBestServer(G_country)
        else
            self.curServerName=lastLoginSvr
        end
    end

    --德国渠道 版本11以后新增深度链接引导功能
    if (G_curPlatName()=="9005001" and G_Version>=11) or (G_curPlatName()=="9005002" and G_Version>=11) or G_curPlatName()=="9005047" then
        --深度链接引导的服务器
        local curServerName=G_getGameURL_SelectServerId()
        if curServerName~=nil and curServerName~="" then
          self.curServerName=curServerName
        end
    end

    self:refreshServerInfo()
    
    local posX=G_VisibleSize.width/2
    self.labelSvrName=GetTTFLabel(getlocal("server",{base.curZoneServerName}),24)
    self.labelSvrName:setPosition(ccp(posX,160-temHight))
    
    if G_getCurChoseLanguage()=="cn" and G_curPlatName()~="4" and G_curPlatName()~="efunandroiddny" then
            self.labelSvrName:setPosition(ccp(posX,160-temHight+20))
    end
    if G_getCurChoseLanguage()=="cn" and G_curPlatName()~="9008001" and G_curPlatName()~="9008002" and G_curPlatName()~="9015001" and G_curPlatName()~="9015002" and G_curPlatName()~="9015002" then
          self.labelSvrName:setPosition(ccp(posX,self.labelSvrName:getPositionY() + 10))
    end

    self.labelSvrName:setAnchorPoint(ccp(0.5,0.5))
    self.labelSvrName:setColor(ccc3(132,222,255))
    

    local function ShowServer()
        if G_checkClickEnable()==false then
            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/settingsDialog/serverListDialog"
        local td=serverListDialog:new()
        local tbArr={getlocal("recentLogin"),getlocal("allServers")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,{"closeBtn_2020.png","closeBtn_Down_2020.png"},getlocal("serverListOpt"),false,7)
        loginGameScene:addChild(dialog,4)
    end

    -- local capInSet = CCRect(42, 26, 10, 10)
    self.serverTxtBg =LuaCCScale9Sprite:createWithSpriteFrameName("loading_serverBg.png",CCRect(50, 26, 10, 2),ShowServer)
    self.serverTxtBg:setContentSize(CCSizeMake(self.labelSvrName:getContentSize().width+20,self.labelSvrName:getContentSize().height+20))
    self.serverTxtBg:ignoreAnchorPointForPosition(false);
    self.serverTxtBg:setAnchorPoint(ccp(0.5,0.5));
    
    self.serverTxtBg:setIsSallow(false)
    self.serverTxtBg:setTouchPriority(-2)
    self.loginLayer:addChild(self.serverTxtBg)
    table.insert(self.aniMationSpTb,self.serverTxtBg)

    self.loginLayer:addChild(self.labelSvrName)
    table.insert(self.aniMationSpTb,self.labelSvrName)
    
    self.serverTxtBg:setPosition(ccp(posX,160-temHight))
    if G_getCurChoseLanguage()=="cn" and G_curPlatName()~="4" and G_curPlatName()~="efunandroiddny" then
            self.serverTxtBg:setPosition(ccp(posX,160-temHight+20))
    end
    if G_getCurChoseLanguage()=="cn" and G_curPlatName()~="9008001" and G_curPlatName()~="9008002" and G_curPlatName()~="9015001" and G_curPlatName()~="9015002" and G_curPlatName()~="9015002" then
          self.serverTxtBg:setPosition(ccp(posX,self.serverTxtBg:getPositionY() + 10))
    end
    local serverTxtBgInitPosY = self.serverTxtBg:getPositionY()
    base:fastTickInit()
    if G_isIOS()==false  then
        JInterface:apiCall(9006,"")
    end

    if base.switchServerTime==0 then --uc等平台要求第一次登录时必须弹出平台的登录界面
         if  platCfg.platCfgShowPlatLoginScene[G_curPlatName()]~=nil then
             local function loginAuto()
              if self.loginPopup == true then
                 if self.fastTickID~=nil then
                    CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fastTickID) 
                 end
                 if self.showTime == 0 then
                   loginGamePlat()
                   self.loginPopup=false
                   if self.effectSp then
                    self.effectSp:stopAllActions()
                   end
                   self.showTime=1
                 end
              end

             end
            self.fastTickID=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(loginAuto,0, false)
         end
    else
      if isAccount==true then
        if  platCfg.platCfgShowPlatLoginScene[G_curPlatName()]~=nil then
             local function loginAuto()
              if self.loginPopup == true then
                 if self.fastTickID~=nil then
                    CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fastTickID) 
                 end
                 --PlatformManage:shared():switchAccount()
                 print("fastTickID........",self.showTime)

                 if self.showTime==0 then
                   PlatformManage:shared():switchAccount()
                   self.loginPopup=false
                   if self.effectSp then
                    self.effectSp:stopAllActions()
                   end
                   self.showTime=1
                   G_showLoginLoading(10)
                 end
              end

             end
             self.fastTickID=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(loginAuto,0, false)
         end
      end
    end

  if G_curPlatName()=="9014001" or G_curPlatName()=="9014002" or G_curPlatName()=="9014005" then
    local function toSwitchAccount( ... )
      if PlatformManage~=nil then
        --base:changeServer()
        PlatformManage:shared():switchAccount();
      end
    end
    --local switchAccountBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",toSwitchAccount,nil,getlocal("changeAccount"),25)
    local switchAccountBtn=GetButtonItem("ChangeBtn.png","ChangeBtn_Down.png","ChangeBtn_Down.png",toSwitchAccount,nil,nil,nil)
    local btnLabel=GetTTFLabelWrap(getlocal("changeAccount"),25,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    btnLabel:setPosition(ccp(switchAccountBtn:getContentSize().width/2,0))
    switchAccountBtn:addChild(btnLabel)
    switchAccountBtn:setScale(0.8)
    local switchAccountMenu=CCMenu:createWithItem(switchAccountBtn);
    switchAccountMenu:setPosition(ccp(530,170))
    switchAccountMenu:setTouchPriority(-2);
    self.loginLayer:addChild(switchAccountMenu)
    table.insert(self.aniMationSpTb,switchAccountMenu)
  elseif (G_curPlatName()=="9009002" and G_Version>=7) or (G_curPlatName()=="9009001" and G_Version>=4) then
        local function toSwitchAccount( ... )
            if PlatformManage~=nil then
            --base:changeServer()
            print("switchAccount.....")
                PlatformManage:shared():switchAccount()
            end
        end

        local switchAccountBtn=GetButtonItem("loading_btn.png","loading_btn_down.png","loading_btn.png",toSwitchAccount,nil,getlocal("changeAccount"),25)
        switchAccountBtn:setAnchorPoint(ccp(1,1))
        switchAccountBtn:setScale(0.8)
        local switchAccountMenu=CCMenu:createWithItem(switchAccountBtn)
        switchAccountMenu:setAnchorPoint(ccp(1,1))
        switchAccountMenu:setPosition(ccp(self.loginLayer:getContentSize().width,self.loginLayer:getContentSize().height))
        switchAccountMenu:setTouchPriority(-3)
        self.loginLayer:addChild(switchAccountMenu)
        table.insert(self.aniMationSpTb,switchAccountMenu)

  end

    if G_checkShow3kModeBtn() == true then
        isAccount = false
    end
    self:showAni(isAccount)

    self:initTick()


    if G_loginType==2 and base.switchServerTime==0 and (G_curPlatName()=="20" or G_curPlatName()=="androidjapan" or G_curPlatName()=="31")then
            local function loginAuto()
                 if self.fastTickID~=nil then
                        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fastTickID)
                 end
                            local lastLoginTp=CCUserDefault:sharedUserDefault():getStringForKey("rayjoyAccountLastLoginType")

                            if lastLoginTp=="" then
                                do
                                    return
                                end
                            end
                            base.loginAccountType=tonumber(lastLoginTp)
                            if base.loginAccountType==0 then --fb账号
                                      --[[
                                      G_loginAccountType=1
                                      local tmpTb={}
                                      tmpTb["action"]="facebookLogin"
                                      local cjson=G_Json.encode(tmpTb)
                                      G_accessCPlusFunction(cjson)
                                      ]]
                                      loginGamePlat()
                            elseif base.loginAccountType==1 then  --rayjoy账号
                                 local luname=CCUserDefault:sharedUserDefault():getStringForKey("rayjoyAccountUname")
                                 local lpwd=CCUserDefault:sharedUserDefault():getStringForKey("rayjoyAccountPwd")
                                 base.tmpUserName=luname
                                 base.tmpUserPassword=lpwd

                                 self:loginByPlatAccout(luname,lpwd)
                            elseif base.loginAccountType==2 then
                                 loginGame()
                            end
            end
            self.fastTickID=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(loginAuto,0, false)
    end
    if CCUserDefault:sharedUserDefault():getStringForKey("customServer1")~="" then
        self:enterServerInfo()
    end

    
--kakao的特殊登录逻辑
  if(G_isKakao()) and (base.platformUserId==nil)then
      self:showkakaoLoginScene()
  end
  
        if G_curPlatName()=="9001001" or G_curPlatName()=="9001002" or G_curPlatName()=="9001003" or G_curPlatName()=="9001007" or G_curPlatName()=="9002001" or G_curPlatName()=="9002002" or G_curPlatName()=="9002004" or G_curPlatName()=="9003001" or G_curPlatName()=="9003072" or G_curPlatName()=="9003073" or G_curPlatName()=="9003074" or G_curPlatName()=="9003075" or  G_curPlatName()=="9003076" or  G_curPlatName()=="9003077" or  G_curPlatName()=="9003079" or  G_curPlatName()=="9003082" or  G_curPlatName()=="9003083" or  G_curPlatName()=="9003084" or G_curPlatName()=="9003089" or G_curPlatName()=="9010001" or G_curPlatName()=="0" or G_curPlatName()=="9003096" then

            local banhaoLb=GetTTFLabel("新广出审[2016]116号",20)
            if G_curPlatName()=="9010001"  or G_curPlatName()=="0"  then
                banhaoLb:setString("新广出审[2016]4317 号")
            end
            banhaoLb:setPosition(ccp(self.loginLayer:getContentSize().width-10,self.loginLayer:getContentSize().height-6))
            banhaoLb:setAnchorPoint(ccp(1,1))
            --banhaoLb:setColor(G_ColorBlack)
            self.loginLayer:addChild(banhaoLb,100)
            local lbBg = CCSprite:create("public/loadingTipBg.png")
            if lbBg~=nil then
                lbBg:setAnchorPoint(ccp(1,0.5))
                lbBg:setPosition(ccp(self.loginLayer:getContentSize().width,G_getPy(banhaoLb)-G_getH(banhaoLb)/2))
                lbBg:setScaleX((banhaoLb:getContentSize().width+20)/lbBg:getContentSize().width)
                lbBg:setScaleY(1.2)
                lbBg:setOpacity(200)
                self.loginLayer:addChild(lbBg,90)
            end

            local lbStr="文网文证： 沪网文[2017]5602-438号"
            G_addLb(self.loginLayer, ccp(2, G_getPy(banhaoLb)), lbStr, 20, {anchorCcp=ccp(0,1)})
        end

     if G_getCurChoseLanguage()=="cn" and G_curPlatName()~="9008001" and G_curPlatName()~="9008002" and G_curPlatName()~="9015001" and G_curPlatName()~="9015002" and G_curPlatName()~="9015002" then
            local healthGameTxt1="抵制不良游戏，拒绝盗版游戏。"
            local healthGameTxt2="注意自我保护，谨防受骗上当。"
            local healthGameTxt3="适度游戏益脑，沉迷游戏伤身。"
            local healthGameTxt4="合理安排时间，享受健康生活。"
            local healthGameTxt5="文网游备字〔2015〕Ｍ-SLG 0657号 ISBN: 978-7-89393-159-8 ICP证号：沪ICP备14043922号-55A"
            local healthGameTxt6="沪新出科数[2016]597 号    ISBN 978-7-7979-2874-8"
            local healthGameTxt7="出版单位:上海科学技术文献出版社有限公司 著作权人:喀什小鼎网络科技有限公司"
            local healthGameTxt8="出版单位:上海科学技术文献出版社有限公司 著作权人:大圣互动（天津）科技有限公司"
            local healthGameTxt9="本网络游戏适合年满12周岁以上的用户使用；为了您的健康，请合理控制游戏时间。游戏内容为剧情需要，请勿模仿。"
            
            local healthGameLabel1=CCLabelTTF:create(healthGameTxt1..healthGameTxt2,"Helvetica-bold",16)
            healthGameLabel1:setAnchorPoint(CCPointMake(0.5,0.5))
            healthGameLabel1:setPosition(ccp(320,healthGameLabel1:getContentSize().height+40))
            self.loginLayer:addChild(healthGameLabel1,90)
            healthGameLabel1:setColor(ccc3(100,142,160))

            local healthGameLabel2=CCLabelTTF:create(healthGameTxt3..healthGameTxt4,"Helvetica-bold",16)
            healthGameLabel2:setAnchorPoint(CCPointMake(0.5,0.5))
            healthGameLabel2:setPosition(ccp(320,healthGameLabel1:getPositionY()-healthGameLabel1:getContentSize().height))
            self.loginLayer:addChild(healthGameLabel2,90)
            healthGameLabel2:setColor(ccc3(100,142,160))

            local healthGameLabel3=CCLabelTTF:create(healthGameTxt5,"Helvetica",12)
            if G_curPlatName()=="9010001" then
                healthGameLabel3:setString(healthGameTxt6)
            end
            healthGameLabel3:setAnchorPoint(CCPointMake(0.5,0))
            healthGameLabel3:setPosition(ccp(310,2))
            self.loginLayer:addChild(healthGameLabel3,90)
            healthGameLabel3:setColor(ccc3(117,117,117))

            local function clickLabelHandler()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local url = "https://beian.miit.gov.cn" 
                local tmpTb={}
                tmpTb["action"]="openUrl"
                tmpTb["parms"]={}
                tmpTb["parms"]["url"]=G_getIsMustHttps(tostring(url))
                local cjson=G_Json.encode(tmpTb)
                G_accessCPlusFunction(cjson)
            end
            G_addScale9Sp(self.loginLayer, ccp(G_getPx(healthGameLabel3)+G_getW(healthGameLabel3)/2,0), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(180, G_getH(healthGameLabel3)*2.5), {anchorCcp=ccp(1,0), childNum=91, opacity=0, callFun=clickLabelHandler, touchNum=6})

            if G_curPlatName()~="9010001" then
              function gotoWebSite()
                --   local tmpTb={}
                --   tmpTb["action"]="openUrl"
                --   tmpTb["parms"]={}
                --   tmpTb["parms"]["url"]=G_getIsMustHttps("http://sq.ccm.gov.cn:80/ccnt/sczr/service/business/emark/gameNetTag/4028c08c4f2a52e8014f818ad28c0f17")
                --   local cjson=G_Json.encode(tmpTb)
                --   G_accessCPlusFunction(cjson)
              end
              local addUrlIcon = LuaCCSprite:createWithFileName("public/3kElectronicTag.png",gotoWebSite)
              addUrlIcon:setScaleY(12/addUrlIcon:getContentSize().height)
              addUrlIcon:setScaleX(12/addUrlIcon:getContentSize().width)
              addUrlIcon:setAnchorPoint(ccp(0.5,0))
              self.loginLayer:addChild(addUrlIcon,90)
              addUrlIcon:setPosition(ccp(healthGameLabel3:getPositionX() - healthGameLabel3:getContentSize().width/2 - 10,2))

              function gotoWebSite2()
                --   local tmpTb={}
                --   tmpTb["action"]="openUrl"
                --   tmpTb["parms"]={}
                --   tmpTb["parms"]["url"]=G_getIsMustHttps("http://sq.ccm.gov.cn/ccnt/sczr/service/business/emark/toDetail/4028c08e4acd2047014acdff453600b0")
                --   local cjson=G_Json.encode(tmpTb)
                --   G_accessCPlusFunction(cjson)
              end
              local addUrlIcon2 = LuaCCSprite:createWithFileName("public/3kElectronicTag2.png",gotoWebSite2)
              addUrlIcon2:setScaleY(12/addUrlIcon:getContentSize().height)
              addUrlIcon2:setScaleX(12/addUrlIcon:getContentSize().width)
              addUrlIcon2:setAnchorPoint(ccp(0.5,0))
              self.loginLayer:addChild(addUrlIcon2,90)
              addUrlIcon2:setPosition(ccp(healthGameLabel3:getPositionX() - healthGameLabel3:getContentSize().width/2 - 10 - addUrlIcon2:getContentSize().width-2,2))
            end

            local healthGameLabel9=CCLabelTTF:create(healthGameTxt9,"Helvetica",12)
            healthGameLabel9:setAnchorPoint(CCPointMake(0.5,0))
            healthGameLabel9:setPosition(ccp(320,healthGameLabel1:getPositionY() + healthGameLabel1:getContentSize().height/2 + 2))
            self.loginLayer:addChild(healthGameLabel9,90)
            healthGameLabel9:setColor(ccc3(117,117,117))

            local healthGameLabel4=CCLabelTTF:create(healthGameTxt7,"Helvetica",12)
            if G_curPlatName()=="9010001" then
                healthGameLabel4:setString(healthGameTxt8)
            end
            healthGameLabel4:setAnchorPoint(CCPointMake(0.5,0))
            healthGameLabel4:setPosition(ccp(310,17))
            self.loginLayer:addChild(healthGameLabel4,90)
            healthGameLabel4:setColor(ccc3(117,117,117))

            local healthGameBg = CCSprite:create("public/loadingTipBg.png")
            if healthGameBg~=nil then
                healthGameBg:setAnchorPoint(ccp(0.5,0))
                healthGameBg:setPosition(ccp(healthGameLabel1:getPositionX(),0))
                -- healthGameBg:setScaleX((healthGameLabel1:getContentSize().width+20)/healthGameBg:getContentSize().width)
                healthGameBg:setScaleX(640/healthGameBg:getContentSize().width)
                healthGameBg:setScaleY(3.5)
                healthGameBg:setOpacity(150)
                self.loginLayer:addChild(healthGameBg,89,73)
            end
    end

    if G_isShowSchoolAge() == true then
        G_addPlist("boatImage/3k_schoolAge/schoolAgeImag")
        -- 初始化适龄游戏按钮（3k需求）
        local function schoolAgeHandler()
            G_showSchoolAgeDialog()
        end
        local schoolAgeIdx = tonumber(G_getSchoolAge_3k())
        if schoolAgeIdx ~= nil and (schoolAgeIdx==8 or schoolAgeIdx==12 or schoolAgeIdx==16) then
            local schoolAgeItem = GetButtonItem6("schoolAgeImag_"..schoolAgeIdx..".png", schoolAgeHandler)
            schoolAgeItem:setAnchorPoint(ccp(0.5, 0.5))
            schoolAgeItem:setPosition(G_VisibleSizeWidth - schoolAgeItem:getContentSize().width/2 - 12, (serverTxtBgInitPosY or 140) - 15)
            
            local schoolAgeMenu=CCMenu:createWithItem(schoolAgeItem)
            schoolAgeMenu:setPosition(0, 0)
            schoolAgeMenu:setTouchPriority(-2)
            self.loginLayer:addChild(schoolAgeMenu)
        end
    end

    G_showOverDialog()

    if G_checkShow3kModeBtn() == true then
        local function showBtn()
            self:show3kModeBtn()
        end
        self.btn3kModeTick=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(showBtn, 0.3, false)
    end
end

function loginScene:show3kModeBtn()
    CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.btn3kModeTick) 
    
    if G_checkShow3kModeBtn() == false then
        do return end
    end

    if G_isNull(self.loginLayer) == true then
        do return end
    end

    local checkBgSp
    local function clickCheckHandler()
        if G_isNull(self.loginLayer) == true then
            do return end
        end
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local flag = G_get3kModeSwitch()
        if flag == true then
            G_set3kModeSwitch(false)
            if G_isNull(checkBgSp) == false then
                G_changeSprite(checkBgSp, "newUI_check_1.png")
            end
        else
            G_set3kModeSwitch(true)
            if G_isNull(checkBgSp) == false then
                G_changeSprite(checkBgSp, "newUI_check_2.png")
            end
        end
        statisticsHelper:refreshAppId()
        G_clearServerCfg()
        self:refreshServerNameShow()
    end
    local pic = "newUI_check_1.png" 
    if G_get3kModeSwitch() == true then
        pic = "newUI_check_2.png"
        G_kkkModeToSDK(true)
        statisticsHelper:refreshAppId()
        G_clearServerCfg()
        self:refreshServerNameShow()
    else
        G_kkkModeToSDK(false)
    end
    checkBgSp = G_addSp(self.loginLayer, ccp(40,serverTxtBgInitPosY or 140), pic, {noTouch=true, anchorCcp=ccp(0,0.5), childNum=10})
    local checkBgTouchSp = G_addSp(checkBgSp, getCenterPoint(checkBgSp), pic, {anchorCcp=ccp(0.5,0.5), childNum=-1, layerNum=2, touchNum=3, callFun=clickCheckHandler})
    checkBgTouchSp:setVisible(false)
    
    local lbBgSp = G_addSp(checkBgSp, ccp(G_getW(checkBgSp),G_getH(checkBgSp)/2), "item_numBg.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})
    lbBgSp:setFlipX(true)
    G_addWrapLb(lbBgSp, ccp(5,G_getH(lbBgSp)/2), getlocal("ohosTo3kMode"), 20, G_getW(lbBgSp)-20, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
end

function loginScene:showAni(isAccount)
  --print("showAni......",isAccount)
  if isAccount and (G_curPlatName()=="9003001" or (G_curPlatName()=="9009002" and G_Version>=7) or G_curPlatName()=="9001007") then
    do return end
  end
  --[[if G_curPlatName()=="9003001" then
    local thetmpTb={}
    thetmpTb["action"]="getChannel"
    local thecjson=G_Json.encode(thetmpTb)
    local thechannelid = G_accessCPlusFunction(thecjson)
    local mainChannelID
    if thechannelid then
        mainChannelID=Split(thechannelid,"_")[1]
    end
    if mainChannelID and (mainChannelID=="8" or mainChannelID=="19") then
        do return end
    end
  end--]]
 --[[ if G_curPlatName()=="0" then
     do
        return
     end
  end--]]

  local positionTb={}
  for k,v in pairs(self.aniMationSpTb) do
    positionTb[k]={}
    positionTb[k][1]=v:getPositionX()
    positionTb[k][2]=v:getPositionY()
    v:setPosition(ccp(v:getPositionX(),v:getPositionY()-800))
  end
  --print("aa=",SizeOfTable(self.aniMationSpTb))
  local logoSpIndex=SizeOfTable(self.aniMationSpTb)+1
  positionTb[logoSpIndex]={}
  positionTb[logoSpIndex][1]=self.logoSp:getPositionX()
  positionTb[logoSpIndex][2]=self.logoSp:getPositionY()

  for k,v in pairs(self.aniMationSpTb) do
    local moveTo1=CCMoveTo:create(0.5,ccp(positionTb[k][1],positionTb[k][2]+30))
    local moveTo2=CCMoveTo:create(0.1,ccp(positionTb[k][1],positionTb[k][2]))
    local seq=CCSequence:createWithTwoActions(moveTo1,moveTo2)
    v:runAction(seq)
  end

  self.logoSp:setPosition(ccp(positionTb[SizeOfTable(self.aniMationSpTb)+1][1],positionTb[logoSpIndex][2]+600))
  self.logoSp:setScale(0.5)
  
  -- if platCfg.newLoadingCfg[G_curPlatName()] ~= nil and G_Version and G_Version>=tonumber(platCfg.newLoadingCfg[G_curPlatName()]) then
  if G_getLoadingVersion() == 1 then
    local function callbcak()
      self.loginPopup=true
    end
    local fc= CCCallFunc:create(callbcak)
    local moveTo=CCMoveTo:create(0.5,ccp(positionTb[logoSpIndex][1],positionTb[logoSpIndex][2]))
    local scaleTo=CCScaleTo:create(0.2, 0.8);
    local acArr=CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(scaleTo)
    acArr:addObject(fc)
    local seq=CCSequence:create(acArr)
    self.logoSp:runAction(seq)

    --新版loading动画（2017/11/8）
    self:showAniNew()
    do return end
  end

  local function callbcak()
    if self.effectSp ~=nil then
      self.effectSp:removeFromParentAndCleanup(true)
      self.effectSp=nil
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.effectSp=CCSprite:create("public/logo_effect.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.effectSp:setPosition(getCenterPoint(self.logoSp))
    self.logoSp:addChild(self.effectSp)
    self.effectSp:setOpacity(170)
    local fadeOut1=CCFadeTo:create(0.2,170)
    local rotate=CCRotateTo:create(2, 720)
    local fadeOut2=CCFadeTo:create(0.2,0)
    local delay=CCDelayTime:create(5)
    local acArr=CCArray:create()
    acArr:addObject(fadeOut1)
    acArr:addObject(rotate)
    acArr:addObject(fadeOut2)
    acArr:addObject(delay)
    local seq=CCSequence:create(acArr)

    local repeatForever=CCRepeatForever:create(seq)
    self.effectSp:runAction(repeatForever)
    self.loginPopup=true

  end
  local fc= CCCallFunc:create(callbcak)
  local moveTo=CCMoveTo:create(0.5,ccp(positionTb[logoSpIndex][1],positionTb[logoSpIndex][2]))
  local scaleTo=CCScaleTo:create(0.2, 1);
  local acArr=CCArray:create()
  acArr:addObject(moveTo)
  acArr:addObject(scaleTo)
  acArr:addObject(fc)
  local seq=CCSequence:create(acArr)
  self.logoSp:runAction(seq)
    --粒子效果
  local particleS = CCParticleSystemQuad:create("public/particleSmog.plist")
  particleS.positionType=kCCPositionTypeFree
  particleS:setPosition(ccp(300,-100))
  self.loginLayer:addChild(particleS,1)

  local particleS2 = CCParticleSystemQuad:create("public/particleFire.plist")
  particleS2.positionType=kCCPositionTypeFree
  particleS2:setPosition(ccp(500,-100))
  self.loginLayer:addChild(particleS2,1)

  -- local particleS3 = CCParticleSystemQuad:create("public/particleFlake.plist")
  -- particleS3.positionType=kCCPositionTypeFree
  -- particleS3:setPosition(ccp(150,540))
  -- self.loginLayer:addChild(particleS3,1)

  local loadingBk = CCSprite:create("public/tankLoadingBg.png")
  loadingBk:setPosition(ccp(320,300));
  CCDirector:sharedDirector():getRunningScene():addChild(loadingBk,10000);
  
  
end



function loginScene:showAniNew()
  --反光 > 海水 >环境光 > 船体高亮 > 开火>前炮管，后炮管>高光>船体
  --船后面就是闪电   之后再是弹道 飞机 远景船
  -- local aniLayer = CCLayer:create()
  -- aniLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
  -- self.loginLayer:addChild(aniLayer,1)

  local aniLayer = tolua.cast(self.loginLayer:getChildByTag(11),"CCSprite")
  if aniLayer == nil then
    do return end
  end
  local aniLayerX,aniLayerY = aniLayer:getPositionX(), aniLayer:getPositionY()

  --播放震屏动画
  local function playSceneAc()
    self.loginLayer:stopAllActions()

    local acArr = CCArray:create()
    acArr:addObject(CCMoveTo:create(0.04,ccp(aniLayerX,aniLayerY + 3)))
    acArr:addObject(CCMoveTo:create(0.08,ccp(aniLayerX,aniLayerY + -3)))
    acArr:addObject(CCMoveTo:create(0.04,ccp(aniLayerX,aniLayerY)))
    aniLayer:runAction(CCSequence:create(acArr))
  end

  local function stopSceneAc()
    aniLayer:stopAllActions()
    aniLayer:setPosition(ccp(aniLayerX,aniLayerY))
  end
  --小船
  local smallShipX,smallShipY = 85, 298
  local smallShipSp = CCSprite:createWithSpriteFrameName("loading_shipSmall.png")
  smallShipSp:setPosition(ccp(smallShipX, smallShipY))
  aniLayer:addChild(smallShipSp,1)

  local smallShipAcArr=CCArray:create()
  smallShipAcArr:addObject(CCMoveTo:create(1.5,ccp(smallShipX,smallShipY - 3)))
  smallShipAcArr:addObject(CCMoveTo:create(1.5,ccp(smallShipX,smallShipY)))
  smallShipSp:runAction(CCRepeatForever:create(CCSequence:create(smallShipAcArr)))


  local feijiPosS = {ccp(372, 652),ccp(413, 754),ccp(414, 613)}--开始坐标
  local feijiPosE = {ccp(-330, 1216),ccp(664, 1200),ccp(-24, 1156)}--结束坐标
  local feijiDT = {2,3,5}--飞行前的延迟时间
  local feijiT = {2,1.5,2}--飞行时间
  for i=1,3 do
    local feijiSp = CCSprite:createWithSpriteFrameName("loading_feiji_"..i..".png")
    if feijiSp then
      feijiSp:setPosition(feijiPosS[i])
      feijiSp:setOpacity(0)
      aniLayer:addChild(feijiSp,1+i)
      local feijiArr = CCArray:create()
      feijiArr:addObject(CCDelayTime:create(feijiDT[i]))
      feijiArr:addObject(CCFadeTo:create(0.1,255))
      feijiArr:addObject(CCMoveTo:create(feijiT[i],feijiPosE[i]))
      feijiArr:addObject(CCFadeTo:create(0.01,0))
      feijiArr:addObject(CCMoveTo:create(0.01,feijiPosS[i]))
      local seq = CCSequence:create(feijiArr)
      feijiSp:runAction(CCRepeatForever:create(seq))
    end
  end

  --子弹
  local ziDanSp = CCSprite:createWithSpriteFrameName("loading_zidan.png")
  aniLayer:addChild(ziDanSp,5)
  ziDanSp:setOpacity(0)

  local turnIndex = 1--子弹轨道
  local posCfg = {ccp(610,810),ccp(-40,736),ccp(160,555),ccp(388,957),ccp(60,878),ccp(650,804),
                 ccp(569,528),ccp(40,912),ccp(-36,667),ccp(669,855),ccp(560,570),
                 ccp(70,758),ccp(-48,653),ccp(659,925),ccp(610,810)
                }

  local function setZiDanRotation()
    local startPos = posCfg[turnIndex]
    local endPos
    local isReset = false
    if turnIndex == SizeOfTable(posCfg) then
      endPos = posCfg[1]
      isReset = true
    else
      endPos= posCfg[turnIndex + 1]
    end
    local rotation
    local radians = math.atan2(math.abs(endPos.y-startPos.y),(math.abs(endPos.x-startPos.x)))
    local angle = radians * (180/3.1415)
    if startPos.x <endPos.x then
      if startPos.y < endPos.y then
        rotation=(90 - angle)
      else
        rotation=(90 + angle)
      end
    else
      if startPos.y < endPos.y then
        rotation=(- 90 + angle)
      else
        rotation=(- 90 - angle)
      end
    end
    ziDanSp:stopAllActions()
    ziDanSp:setRotation(rotation)
    local acArr = CCArray:create()
    acArr:addObject(CCFadeTo:create(0.1,255))
    acArr:addObject(CCDelayTime:create(0.1))
    acArr:addObject(CCFadeTo:create(0.1,0))

    local acArr2 = CCArray:create()
    acArr2:addObject(CCSequence:create(acArr))
    acArr2:addObject(CCMoveTo:create(0.3,endPos))


    local acArr3 = CCArray:create()
    acArr3:addObject(CCDelayTime:create(1))
    acArr3:addObject(CCSpawn:create(acArr2))
    acArr3:addObject(CCCallFunc:create(setZiDanRotation))

    ziDanSp:runAction(CCSequence:create(acArr3))
    if isReset == true then
      turnIndex = 1
    else
      turnIndex = turnIndex + 1
    end
  end
  ziDanSp:setPosition(posCfg[turnIndex])
  ziDanSp:runAction(CCSequence:createWithTwoActions(CCFadeTo:create(0.1,255),CCCallFunc:create(setZiDanRotation)))

  --反光
  -- local fanGuangSp = CCSprite:createWithSpriteFrameName("loading_fg_1.png")
  -- fanGuangSp:setPosition(ccp(439, 209))
  -- aniLayer:addChild(fanGuangSp,10)

  local shipX,shipY = 352,626
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local loadingShip = CCSprite:create("scene/loadingImage/loadingShip.png")
  local naturalLightSp = CCSprite:create("scene/loadingImage/loading_light.png")
  local gaoguangSp = CCSprite:create("scene/loadingImage/loading_shipGaoGuang.png")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  naturalLightSp:setScale(math.max(aniLayer:getContentSize().width/naturalLightSp:getContentSize().width,aniLayer:getContentSize().height/naturalLightSp:getContentSize().height))
  loadingShip:setPosition(ccp(shipX,shipY))
  aniLayer:addChild(loadingShip,7)


  local addX,addY = - (shipX - loadingShip:getContentSize().width/2), - (shipY - loadingShip:getContentSize().height/2)
  local qianPaoGuanSp = CCSprite:createWithSpriteFrameName("loading_qianPaoGuan_1.png")
  qianPaoGuanSp:setPosition(ccp(382 + addX, 574 + addY))
  loadingShip:addChild(qianPaoGuanSp,1)

  local houPaoGuanSp = CCSprite:createWithSpriteFrameName("loading_houPaoGuan_1.png")
  houPaoGuanSp:setPosition(ccp(519 + addX, 554 + addY))
  loadingShip:addChild(houPaoGuanSp,2)

  --船的动作
  local shipAcArr=CCArray:create()
  local moveArr1=CCArray:create()
  moveArr1:addObject(CCMoveTo:create(1.5,ccp(shipX,shipY - 10)))
  moveArr1:addObject(CCRotateTo:create(1.5, -1))

  local moveArr2=CCArray:create()
  moveArr2:addObject(CCMoveTo:create(1.5,ccp(shipX,shipY)))
  moveArr2:addObject(CCRotateTo:create(1.5, -1))

  shipAcArr:addObject(CCSpawn:create(moveArr1))
  shipAcArr:addObject(CCSpawn:create(moveArr2))
  loadingShip:runAction(CCRepeatForever:create(CCSequence:create(shipAcArr)))
  
  local fireUnitDelay,paoGuanUnitDelay  = 0.07,0.1
  local qianFireSp,houFireSp

  local gaoLiangSp = CCSprite:createWithSpriteFrameName("loading_shipGaoLiang.png")
  gaoLiangSp:setPosition(ccp(427 + addX, 415 + addY))
  loadingShip:addChild(gaoLiangSp,5)
  gaoLiangSp:setVisible(false)
  G_setBlendFunc(gaoLiangSp, GL_SRC_ALPHA, GL_ONE)


  local function qianPaoGuanAcPlay()
    local animArr=CCArray:create()
    for i=1,3 do
      animArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("loading_qianPaoGuan_"..i..".png"))
    end
    local animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(paoGuanUnitDelay)
    qianPaoGuanSp:runAction(CCAnimate:create(animation))
  end

  local function houPaoGuanAcPlay()
    local animArr=CCArray:create()
    for i=1,3 do
      animArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("loading_houPaoGuan_"..i..".png"))
    end
    local animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(paoGuanUnitDelay)
    houPaoGuanSp:runAction(CCAnimate:create(animation))
  end

  local function qianFireRemove()
    if qianFireSp then
      qianFireSp:stopAllActions()
      qianFireSp:removeFromParentAndCleanup(true)
      qianFireSp = nil
    end
  end

  local function playQianFireAc()
    if qianFireSp then
      qianFireSp:stopAllActions()
      qianFireSp:removeFromParentAndCleanup(true)
      qianFireSp = nil
    end
    qianFireSp = CCSprite:createWithSpriteFrameName("loading_fire_1.png")
    qianFireSp:setPosition(ccp(478 + addX, 697 + addY))
    loadingShip:addChild(qianFireSp,7)
    local qianFireAnimArr=CCArray:create()
    for i=1,21 do
      qianFireAnimArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("loading_fire_"..i..".png"))
    end
    local qianFireAnimation=CCAnimation:createWithSpriteFrames(qianFireAnimArr)
    qianFireAnimation:setDelayPerUnit(fireUnitDelay)
    qianFireSp:runAction(CCAnimate:create(qianFireAnimation))

    gaoLiangSp:setVisible(true)
    gaoLiangSp:setOpacity(255)
    -- fanGuangSp:setVisible(true)

    -- local fanGuangAnimArr=CCArray:create()
    -- for i=1,25 do
    --   fanGuangAnimArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("loading_fg_"..i..".png"))
    -- end
    -- local fanGuangAnimation=CCAnimation:createWithSpriteFrames(fanGuangAnimArr)
    -- fanGuangAnimation:setDelayPerUnit(0.2)
    -- fanGuangSp:runAction(CCRepeatForever:create(CCAnimate:create(fanGuangAnimation)))

    playSceneAc()
  end
  
  local function houFireRemove()
    if houFireSp then
      houFireSp:stopAllActions()
      houFireSp:removeFromParentAndCleanup(true)
      houFireSp = nil
    end
    qianPaoGuanSp:stopAllActions()
    houPaoGuanSp:stopAllActions()

    gaoLiangSp:stopAllActions()
    gaoLiangSp:setVisible(false)
    -- fanGuangSp:stopAllActions()
    -- fanGuangSp:setVisible(false)
  end

  local function HideGaoLiang()
    gaoLiangSp:runAction(CCFadeTo:create(0.3,0))
  end

  local function playHouFireAc()
    if houFireSp then
      houFireSp:stopAllActions()
      houFireSp:removeFromParentAndCleanup(true)
      houFireSp = nil
    end
    houFireSp = CCSprite:createWithSpriteFrameName("loading_fire_1.png")
    houFireSp:setPosition(ccp(606 + addX, 678 + addY))
    loadingShip:addChild(houFireSp,6)

    local houFireAnimArr=CCArray:create()
    for i=1,21 do
      houFireAnimArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("loading_fire_"..i..".png"))
    end
    local houFireAnimation=CCAnimation:createWithSpriteFrames(houFireAnimArr)
    houFireAnimation:setDelayPerUnit(fireUnitDelay)
    houFireSp:runAction(CCAnimate:create(houFireAnimation))
    
    playSceneAc()
  end
  
  local fireDelay = 0.5--两个开炮口的开炮时间间隔
  local shipAcArr2 = CCArray:create()
  shipAcArr2:addObject(CCDelayTime:create(1.2))
  shipAcArr2:addObject(CCCallFunc:create(qianPaoGuanAcPlay))
  shipAcArr2:addObject(CCDelayTime:create(0.2))
  shipAcArr2:addObject(CCCallFunc:create(playQianFireAc))
  shipAcArr2:addObject(CCDelayTime:create(fireDelay))
  shipAcArr2:addObject(CCCallFunc:create(houPaoGuanAcPlay))
  shipAcArr2:addObject(CCDelayTime:create(0.2))
  shipAcArr2:addObject(CCCallFunc:create(playHouFireAc))
  shipAcArr2:addObject(CCDelayTime:create(21 * fireUnitDelay - fireDelay))
  shipAcArr2:addObject(CCCallFunc:create(qianFireRemove))
  shipAcArr2:addObject(CCCallFunc:create(HideGaoLiang))
  shipAcArr2:addObject(CCDelayTime:create(fireDelay))
  shipAcArr2:addObject(CCCallFunc:create(houFireRemove))
  loadingShip:runAction(CCRepeatForever:create(CCSequence:create(shipAcArr2)))

  
  --自然光
  naturalLightSp:setAnchorPoint(ccp(0.5,0.5))
  naturalLightSp:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/2))
  aniLayer:addChild(naturalLightSp,8)
  naturalLightSp:setVisible(false)


  --海水
  local waterSp = CCSprite:createWithSpriteFrameName("loading_water_1.png")
  waterSp:setAnchorPoint(ccp(0.5,0))
  waterSp:setPosition(ccp(G_VisibleSizeWidth/2, 0))
  aniLayer:addChild(waterSp,9)

  local waterAnimArr=CCArray:create()
  for i=1,20 do
    waterAnimArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("loading_water_"..i..".png"))
  end

  local waterAnimation=CCAnimation:createWithSpriteFrames(waterAnimArr)
  waterAnimation:setDelayPerUnit(0.07)
  waterSp:runAction(CCRepeatForever:create(CCAnimate:create(waterAnimation)))

  --闪电
  local lightSp = CCSprite:createWithSpriteFrameName("loading_shanDian_1_1.png")
  lightSp:setAnchorPoint(ccp(0,1))
  lightSp:setPosition(ccp(0, 1136))
  aniLayer:addChild(lightSp,6)

  local lightAnimArr1 = CCArray:create()
  for i=1,7 do
    lightAnimArr1:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("loading_shanDian_1_"..i..".png"))
  end

  local lightAnimation1=CCAnimation:createWithSpriteFrames(lightAnimArr1)
  lightAnimation1:setDelayPerUnit(0.05)


  local lightAnimArr2 = CCArray:create()
  for i=1,6 do
    lightAnimArr2:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("loading_shanDian_2_"..i..".png"))
  end

  local lightAnimation2=CCAnimation:createWithSpriteFrames(lightAnimArr2)
  lightAnimation2:setDelayPerUnit(0.05)
  
  
  gaoguangSp:setPosition(ccp(353 + addX, 696 + addY))
  loadingShip:addChild(gaoguangSp,3)
  gaoguangSp:setVisible(false)

  local function showGaoGuang()
    gaoguangSp:setVisible(true)
    gaoguangSp:setOpacity(255)

    local acArr = CCArray:create()
    acArr:addObject(CCDelayTime:create(0.1))
    acArr:addObject(CCFadeTo:create(0.1,0))
    gaoguangSp:runAction(CCSequence:create(acArr))

    naturalLightSp:setVisible(true)
    naturalLightSp:setOpacity(255)

    local acArrN = CCArray:create()
    acArrN:addObject(CCDelayTime:create(0.1))
    acArrN:addObject(CCFadeTo:create(0.1,0))
    naturalLightSp:runAction(CCSequence:create(acArrN))
  end

  local function HideGaoGuang()
    gaoguangSp:stopAllActions()
    gaoguangSp:setVisible(false)
    naturalLightSp:stopAllActions()
    naturalLightSp:setVisible(false)
  end

  local fadeOut = CCFadeTo:create(0.02,0)
  local fadeIn = CCFadeTo:create(0.02,255)
  local lightAcArr = CCArray:create()
  lightAcArr:addObject(CCDelayTime:create(1.5))
  lightAcArr:addObject(fadeIn)
  lightAcArr:addObject(CCCallFunc:create(showGaoGuang))
  lightAcArr:addObject(CCAnimate:create(lightAnimation1))
  lightAcArr:addObject(fadeOut)
  lightAcArr:addObject(CCCallFunc:create(HideGaoGuang))

  lightAcArr:addObject(CCDelayTime:create(1))
  lightAcArr:addObject(fadeIn)
  lightAcArr:addObject(CCCallFunc:create(showGaoGuang))
  lightAcArr:addObject(CCAnimate:create(lightAnimation2))
  lightAcArr:addObject(fadeOut)
  lightAcArr:addObject(CCCallFunc:create(HideGaoGuang))

  lightSp:runAction(CCRepeatForever:create(CCSequence:create(lightAcArr)))

end



function loginScene:close()
    if self.loginLayer then
      local aniLayer = tolua.cast(self.loginLayer:getChildByTag(11),"CCSprite")
      if aniLayer and aniLayer.parent then
        aniLayer:removeAllChildrenWithCleanup(true)
        aniLayer:removeFromParentAndCleanup(true)
        aniLayer = nil
      end
    end
    self.isShowing=false
    self.curServerName=nil
    self.labelLastLogin=nil  --显示的账号类型   推荐？已选？上次登陆
    self.labelSvrName=nil  --与显示账号对应的服务器名称
    self.loginLayer=nil
    self.selectedSvr=false
    self.aniMationSpTb={}
    self.logoSp=nil
    self.effectSp=nil
    self.loginPopup=false
    self.showTime=0
    if platCfg.platCfgBMImage[G_curPlatName()]~=nil then
      CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("kunlunImage/bubbleImage.plist")
      CCTextureCache:sharedTextureCache():removeTextureForKey("kunlunImage/bubbleImage.pvr.ccz")
    end
    
    -- if platCfg.newLoadingCfg[G_curPlatName()] ~= nil and G_Version and G_Version>=tonumber(platCfg.newLoadingCfg[G_curPlatName()]) then
    if G_getLoadingVersion() == 1 then
      CCTextureCache:sharedTextureCache():removeTextureForKey("scene/lodingxin_black.jpg")
      CCTextureCache:sharedTextureCache():removeTextureForKey("scene/loadingImage/loading_light.png")
      CCTextureCache:sharedTextureCache():removeTextureForKey("scene/loadingImage/loading_shipGaoGuang.png")
      CCTextureCache:sharedTextureCache():removeTextureForKey("scene/loadingImage/loadingShip.png")
    end
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("scene/loadingImage/loadingImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("scene/loadingImage/loadingImage.png")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("scene/loadingImage/loadingImage2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("scene/loadingImage/loadingImage2.png")
end

function loginScene:setSelectServer(serverName)
    if self.labelSvrName~=nil then
        self.labelSvrName:setString(getlocal("server",{GetServerName(Split(serverName,",")[2])}))
        self.serverTxtBg:setContentSize(CCSizeMake(self.labelSvrName:getContentSize().width+20,self.labelSvrName:getContentSize().height+20))
    end
    if self.labelLastLogin~=nil then
        self.labelLastLogin:setString(getlocal("choicedServer"))
        self.curServerName=serverName
        self.labelSvrName:setString(Split(serverName,",")[2])
        self.labelSvrName:setString(getlocal("server",{GetServerName(Split(serverName,",")[2])}))
        self.serverTxtBg:setContentSize(CCSizeMake(self.labelSvrName:getContentSize().width+20,self.labelSvrName:getContentSize().height+20))
    else
        self.selectedSvr=true
        self.curServerName=serverName
    end
    base.curServerCfgName=self.curServerName
    base.curZoneServerName=GetServerName(Split(self.curServerName,",")[2])
    ----记录当前选择的服务器的zoneID
    local k1,k2=Split(self.curServerName,",")[1],Split(self.curServerName,",")[2]
    local serverData=serverCfg:getServerInfo(k1,k2)
    local svrIP=Split(serverData.ip,",")[1]
         local userIP=serverData.userip
serverCfg.baseUrl="http://"..userIP..serverData.domain
    serverCfg.statisticsUrl="http://"..svrIP..serverCfg.statisticsDir
    ---以下快用合并服到越狱，特殊处理
    if G_curPlatName()=="1" or G_curPlatName()=="42" then
        if tonumber(serverData.zoneid)>12 then
            serverCfg.statisticsUrl="http://tank-ky-web02.raysns.com"..serverCfg.statisticsDir
        end
    end
    ---以上快用合并服到越狱，特殊处理
     serverCfg.payUrl="http://"..svrIP..serverCfg.payDir
            base.serverIp=svrIP
       base.serverUserIp=userIP
        base.loginurl=serverData.loginurl
    base.payurl=serverData.payurl
    base.orderurl=serverData.orderurl
    base.curZoneID=serverData.zoneid
    base.curOldZoneID=serverData.oldzoneid
    base.curCountry=k1
    base.curArea=k2
    ----
    base.startTs = serverData.startTs or -1 --这个服务器开服时间
end

function loginScene:createNewRole(callBackHandler,cuid)
    --PlayEffect(audioCfg.mouseClick)
    local function touch()
    
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

    local bgSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelBg.png",CCRect(168, 86, 10, 10),touch)
    
  local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    bgSp:setContentSize(rect)
    bgSp:setPosition(CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
   bgSp:ignoreAnchorPointForPosition(false)
    self.loginLayer:addChild(bgSp,3)
    bgSp:setTouchPriority(-21);
    bgSp:setIsSallow(true)
    
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    local titleLb=GetTTFLabel(getlocal("createRoleTitle"),40)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(bgSp:getContentSize().width/2,bgSp:getContentSize().height-titleLb:getContentSize().height/2-15))
    bgSp:addChild(titleLb)
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        bgSp:removeFromParentAndCleanup(true)
     end
   local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
        closeBtnItem:setPosition(0, 0)
        closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-34)
    closeBtn:setPosition(ccp(rect.width-closeBtnItem:getContentSize().width,rect.height-closeBtnItem:getContentSize().height))
    bgSp:addChild(closeBtn)

    
  local function bgAnimationSelected()
    local scaleTo=CCScaleTo:create(0.1, 1);
    local fadeOut=CCTintTo:create(0.1,255,255,255)
    --local fadeOut=CCFadeTo:create(0.1,255)
    local carray=CCArray:create()
    carray:addObject(scaleTo)
    carray:addObject(fadeOut)
    local spa=CCSpawn:create(carray)
    return spa;
  end
  
  local function bgAnimationSelected2()
    local scaleTo=CCScaleTo:create(0.1, 0.7);
    local fadeOut=CCTintTo:create(0.1,150,150,150)
    --local fadeOut=CCFadeTo:create(0.1,60)
    local carray=CCArray:create()
    carray:addObject(scaleTo)
    carray:addObject(fadeOut)
    local spa=CCSpawn:create(carray)
    return spa;
  end

    local roleType=1;
    local roleName="";
    local roleTb={"public/man.png","public/woman.png"}
    local rolePh={}
    local function touchPhoto(object,name,tag)
    local sp1=bgSp:getChildByTag(tag);
   local sp2=sp1:getChildByTag(2);
    local spa1=bgAnimationSelected()
         sp1:runAction(spa1)
    local fadeOut=CCTintTo:create(0.1,255,255,255)
    sp2:runAction(fadeOut)
        
    for k,v in pairs(rolePh) do
        if v:getTag()~=tag then

     local spa1=bgAnimationSelected2()
     local sp2=v:getChildByTag(2);
     local fadeOut=CCTintTo:create(0.1,150,150,150)
            v:runAction(spa1)
     sp2:runAction(fadeOut)

        end
    end

        roleType=tag;

    end
    local sign=0;
    local function touchBg()
    
    end
    for k,v in pairs(roleTb) do
       sign=sign+1
       local name=v
       local spBg=LuaCCSprite:createWithSpriteFrameName("framebtn.png",touchPhoto);
       local chSp= LuaCCSprite:createWithFileName(name,touchBg);
   chSp:setTag(2)
       if sign<=3 then
           spBg:setPosition(ccp(185+(sign-1)*270,bgSp:getContentSize().height/2+100));
           chSp:setPosition(getCenterPoint(spBg));
       else
           spBg:setPosition(ccp(155+(sign-4)*160,bgSp:getContentSize().height/2-270));
           chSp:setPosition(getCenterPoint(spBg));
       end
   if k==2 then
      spBg:setScale(0.7)
  spBg:setColor(ccc3(150,150,150))
  chSp:setColor(ccc3(150,150,150))
   end
       spBg:setTag(sign);
       spBg:setIsSallow(true)
       spBg:setTouchPriority(-32)
       rolePh[k]=spBg
       bgSp:addChild(spBg,1)
       spBg:addChild(chSp,2)
    end
    
    
    local function tthandler()
    
    end
    local function callBackXHandler(fn,eB,str)
        if str~=nil then
            if type(str)=="string" and G_utfstrlen(str,true)>20 then
                str=G_stringGetAt(str,1,20)
            end
           roleName=str;
           roleName=G_stringGsub(roleName," ","")
           if self.clickHereTipLabel~=nil then
                self.clickHereTipLabel:setVisible(false)
           end
        end
    end
    

    local nameBox=LuaCCScale9Sprite:createWithSpriteFrameName("inputNameBg.png",CCRect(70,35,1,1),tthandler)
    nameBox:setContentSize(CCSize(420,80))
    nameBox:setPosition(ccp(bgSp:getContentSize().width/2,220))
    bgSp:addChild(nameBox)
    
    local targetBoxLabel=GetTTFLabel("",30)
    targetBoxLabel:setAnchorPoint(ccp(0,0.5))
    targetBoxLabel:setPosition(ccp(10,nameBox:getContentSize().height/2))
    local customEditBox=customEditBox:new()
    local length=20
    if G_curPlatName()=="9010001" then
        length=12
    end
    customEditBox:init(nameBox,targetBoxLabel,"inputNameBg.png",nil,-32,length,callBackXHandler,nil,nil)

    if platCfg.platCfgShowDefaultRoleName[G_curPlatName()]==nil then
--这里开始


    local tipLabel=GetTTFLabel(getlocal("limitLength",{12}),26)
    tipLabel:setAnchorPoint(ccp(0.5,1))
    tipLabel:setPosition(ccp(bgSp:getContentSize().width/2-130,185))
    bgSp:addChild(tipLabel,2)
    tipLabel:setColor(G_ColorGreen)
    
    
    self.clickHereTipLabel=GetTTFLabel("点击这里输入名称",30)
    self.clickHereTipLabel:setAnchorPoint(ccp(0.5,0.5))
    self.clickHereTipLabel:setPosition(ccp(bgSp:getContentSize().width/2,220))
    bgSp:addChild(self.clickHereTipLabel,10)
    self.clickHereTipLabel:setColor(G_ColorYellow)

    local cannotInputLabel=GetTTFLabel(getlocal("cannotInput"),26)
    cannotInputLabel:setAnchorPoint(ccp(0,1))
    cannotInputLabel:setPosition(ccp(bgSp:getContentSize().width/2-20,185))
    bgSp:addChild(cannotInputLabel,2)
    cannotInputLabel:setColor(G_ColorGreen)
    
        local clickHereLabel=GetTTFLabel(getlocal("clickHere"),26)
    clickHereLabel:setAnchorPoint(ccp(0,1))
    clickHereLabel:setPosition(ccp(bgSp:getContentSize().width/2+108,185))
    bgSp:addChild(clickHereLabel,2)
    clickHereLabel:setColor(G_ColorGreen)
    
    local male1={"阿波","阿道","阿尔","阿姆","阿诺","阿奇","埃达","埃德","埃迪","埃尔","埃里","埃玛","埃文","艾比","艾伯","艾布","艾丹","艾德","艾登","艾尔","艾富","艾理","艾伦","艾略","艾谱","艾萨","艾塞","艾丝","艾文","艾西","爱得","爱德","爱迪","爱尔","爱格","爱莉","爱罗","爱曼","安得","安德","安迪","安东","安格","安纳","安其","安斯","奥布","奥德","奥尔","奥古","奥劳","奥利","奥斯","奥特","巴德","巴顿","巴尔","巴克","巴里","巴伦","巴罗","巴奈","巴萨","巴特","巴泽","柏得","柏德","柏格","柏塔","柏特","柏宜","拜尔","拜伦","班克","班奈","班尼","宝儿","保罗","鲍比","鲍伯","贝尔","贝克","贝齐","本恩","本杰","本森","比尔","比利","比其","彼得","毕维","毕夏","宾尔","波顿","波特","波文","伯顿","伯恩","伯里","伯尼"}
    local male2={"伯特","博格","布德","布拉","布莱","布赖","布兰","布朗","布雷","布里","布鲁","布伦","布尼","布兹","采尼","查德","查尔","达尔","达伦","达尼","大卫","戴夫","戴纳","丹尼","丹普","道格","得利","德博","德尔","德里","德维","德文","邓肯","狄克","迪得","迪恩","迪克","迪伦","迪姆","迪斯","蒂安","蒂莫","杜克","杜鲁","多夫","多洛","多明","尔德","尔特","范尼","菲比","菲蕾","菲力","菲利","菲兹","斐迪","费恩","费力","费奇","费兹","费滋","佛里","夫兰","弗德","弗恩","弗兰","弗朗","弗莉","弗罗","弗农","弗瑞","福特","富宾","富兰","盖尔","盖克","高达","高德","戈登","格吉","格拉","格里","格林","格罗","格纳","葛里","葛列","葛瑞","古斯","哈帝","哈乐","哈里","哈利","哈伦","哈瑞","哈威","海顿","海勒","海洛","海曼"}
    local male3={"韩弗","汉克","汉米","汉姆","汉特","赫伯","赫达","赫尔","赫瑟","亨利","华纳","霍伯","霍尔","霍根","霍华","基诺","吉伯","吉蒂","吉恩","吉罗","吉米","吉姆","吉榭","加百","加比","加尔","加菲","加里","加文","迦勒","迦利","嘉比","贾艾","贾斯","杰弗","杰克","杰奎","杰拉","杰罗","杰农","杰瑞","杰西","杰伊","捷勒","卡尔","卡萝","卡洛","卡玛","卡梅","卡斯","卡特","凯尔","凯里","凯理","凯伦","凯撒","凯斯","凯文","凯希","凯伊","康拉","康那","康奈","康斯","考伯","考尔","柯帝","柯利","科迪","科尔","科林","科兹","克拉","克莱","克劳","克雷","克里","克利","克林","克洛","克思","克斯","肯姆","肯尼","寇里","昆廷","拉丁","拉罕","拉里","拉斯","莱德","莱姆","莱斯","赖安","兰德","兰迪","兰斯","兰特","劳伦","劳瑞"}
    
    if platCfg.platCfgDefaultLocal[G_curPlatName()]=="tw"  or (G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004")  then
          male1={"阿波","阿道","阿爾","阿姆","阿諾","阿奇","埃達","埃德","埃迪","埃爾","埃裏","埃瑪","埃文","艾比","艾伯","艾布","艾丹","艾德","艾登","艾爾","艾富","艾理","艾倫","艾略","艾譜","艾薩","艾塞","艾絲","艾文","艾西","愛得","愛德","愛迪","愛爾","愛格","愛莉","愛羅","愛曼","安得","安德","安迪","安東","安格","安納","安其","安斯","奧布","奧德","奧爾","奧古","奧勞","奧利","奧斯","奧特","巴德","巴頓","巴爾","巴克","巴裏","巴倫","巴羅","巴奈","巴薩","巴特","巴澤","柏得","柏德","柏格","柏塔","柏特","柏宜","拜爾","拜倫","班克","班奈","班尼","寶兒","保羅","鮑比","鮑伯","貝爾","貝克","貝齊","本恩","本傑","本森","比爾","比利","比其","彼得","畢維","畢夏","賓爾","波頓","波特","波文","伯頓","伯恩","伯裏","伯尼"}
          male2={"伯特","博格","布德","布拉","布萊","布賴","布蘭","布朗","布雷","布裏","布魯","布倫","布尼","布茲","采尼","查德","查爾","達爾","達倫","達尼","大衛","戴夫","戴納","丹尼","丹普","道格","得利","德博","德爾","德裏","德維","德文","鄧肯","狄克","迪得","迪恩","迪克","迪倫","迪姆","迪斯","蒂安","蒂莫","杜克","杜魯","多夫","多洛","多明","爾德","爾特","範尼","菲比","菲蕾","菲力","菲利","菲茲","斐迪","費恩","費力","費奇","費茲","費滋","佛裏","夫蘭","弗德","弗恩","弗蘭","弗朗","弗莉","弗羅","弗農","弗瑞","福特","富賓","富蘭","蓋爾","蓋克","高達","高德","戈登","格吉","格拉","格裏","格林","格羅","格納","葛裏","葛列","葛瑞","古斯","哈帝","哈樂","哈裏","哈利","哈倫","哈瑞","哈威","海頓","海勒","海洛","海曼"}
          male3={"韓弗","漢克","漢米","漢姆","漢特","赫伯","赫達","赫爾","赫瑟","亨利","華納","霍伯","霍爾","霍根","霍華","基諾","吉伯","吉蒂","吉恩","吉羅","吉米","吉姆","吉榭","加百","加比","加爾","加菲","加裏","加文","迦勒","迦利","嘉比","賈艾","賈斯","傑弗","傑克","傑奎","傑拉","傑羅","傑農","傑瑞","傑西","傑伊","捷勒","卡爾","卡蘿","卡洛","卡瑪","卡梅","卡斯","卡特","凱爾","凱裏","凱理","凱倫","凱撒","凱斯","凱文","凱希","凱伊","康拉","康那","康奈","康斯","考伯","考爾","柯帝","柯利","科迪","科爾","科林","科茲","克拉","克萊","克勞","克雷","克裏","克利","克林","克洛","克思","克斯","肯姆","肯尼","寇裏","昆廷","拉丁","拉罕","拉裏","拉斯","萊德","萊姆","萊斯","賴安","蘭德","蘭迪","蘭斯","蘭特","勞倫","勞瑞"}
    elseif platCfg.platCfgDefaultLocal[G_curPlatName()]=="ko" then
            male1={"알프", "알렉", "앤드", "비네", "클라", "데이", "더글", "페르", "프랜", "프레", "가브", "지오", "길버", "그레", "헤롤", "해레", "험프", "레오", "레위", "마이", "니콜", "파트", "패트", "리차", "로버", "사무", "세바", "데오", "빈센", "비비", "월레", "월리", "아그", "안겔", "비트", "엘리", "플로", "게르", "아이", "파트", "로즈", "사비", "실베", "워니", "크로", "레아", "하데", "데메", "헤르 ", "헤스 ", "헤파", "아프", "아르", "네메", "디오", "페르", "헬리", "사투", "키벨", "유피", "넵투", "불카", "포에", "포르 ", "미네", "프시", "아우", "포세", "하 ", "데메 ", "헤 ", "헤스", "헤 ", "아폴", "아프", "아르", "네메", "디", "에", "페르", "프수", "이오스", "헬리", "셀", "레토", "사투", "키", "레이", "프", "스워", "스더", "랜", "리네", "파트", "렌스", "트루", "게르", "실", "워니", "험"}

            male2={"레", "프시", "케", "불", "누스", "워", "먼", "디", "넵투", "플루", "케", "메르", "베스", "누스", "타", "레스", "톤", "나", "카", "워드", "오스", "리시", "포에", "베누", "디아", "마르", "부스", "스", "나", "나", "시", "스", "스", "에일", "라이", "헤 ", "알리", "트", "린", "리", "아", "라", "소피", "프레", "투나", "아", "르바", "세르", "로라", "토스", "이", "로", "포르", "바", "쿠", "미네", "프로", "아우", "피드", "코스", "소스", "세포", "스", "베", "디", "마르스", "쿠리", "누스", "아나", "테", "르", "스토", "파이", "스티", "로", "테", "시", "오니", "유노", "세", "우스", "유", "테르", "레", "아", "르", "벨", "네스", "레", "바", "리루", "리시", "이", "트", "롤", "오", "디", "스타", "프레", "리"}

            male3={"드", "산더", "류", "딕트", "우드", "비드", "라스", "난드", "스", "드릭", "리엘", "프리", "트", "고리", "드", "이스", "리", "르드", "스", "클", "라스", "아", "릭", "드", "트", "엘", "스찬", "도로", "트", "안", "이스", "암", "니스", "라", "스", "자베스", "렌스", "루드", "리네", "시아", "마리", "나", "스타", "드", "노스", "테나", "스 ", "테르 ", "메스", "티아", "스 ", "디테 ", "미스 ", "시스 ", "니 ", "네 ", "오스 ", "누스 ", "레", "테르 ", "누스", "누스 ", "부스 ", "투나", "르바", "케", "로라 ", "이", "데스", "르", "메스", "티아", "스", "론", "디테", "미스", "스", "소스", "로스", "포네", "케", "피", "오스", "네", "레스", "누스", "레", "디", "오", "레고", "베스", "프리", "르드", "리", "레이", "시아", "라", "베", "드", "르"}

    elseif platCfg.platCfgDefaultLocal[G_curPlatName()]=="en" and (G_curPlatName()=="9012001" or G_curPlatName()=="9012002" or G_curPlatName()=="9012004" or G_curPlatName()=="9012006" or G_curPlatName()=="9012007" or G_curPlatName()=="9012008" or G_curPlatName()=="9012009") then
                male1={"Eden", "Uday", "Zohn", "Iris", "Leon", "Karl", "John", "Quin", "Iwan", "Zona", "Noam", "Mann", "Read", "Oria", "Juli", "Yoko", "Jose", "Zary", "Dale", "Egan", "Milo", "Gant", "Azam", "Leal", "Ewen", "Nyah", "Good", "May", "Orma", "Vico", "Dyer", "Orli", "Lee", "Kent", "Carl", "Nura", "Kyla", "Quy", "Fish", "Ivah", "Rolf", "Gale", "Rick", "Otto", "Yori", "Lyne", "Rich", "Gill", "Zaza", "Ozan", "Zack", "Vivi", "Zina", "Wall", "Berg", "Ward", "Zeus", "Goss", "Gray", "Hays", "Lake", "Fyfe", "Ora", "West", "Dye", "Evy", "Xion", "Cary", "Zion", "Yaro", "Otha", "Nix", "Vann", "Dodd", "Man", "Lea", "Iwi", "Jung", "Hart", "Dell", "Park", "Beal", "Tyus", "Amy", "Abel", "Urit", "Ugra", "Dias", "Lacy", "Cox", "Vin", "Zena", "Uma", "Yaw", "Uri", "King", "Opal", "Tuva", "Rene", "Fred", "Lara", "Rock", "Dent", "Tye", "Koch", "Kane", "Leo", "Yogi", "Eve", "Gary", "Urmi", "Orea", "Tyra", "Burr", "Fox", "Kym", "Zola", "Irma", "Vega", "Max", "Zahi", "Ive", "Fay", "Yvan", "Abe", "Volo", "Dahl", "Mark", "Izzy", "Bean", "Ewan", "Vic", "Ryon", "York", "Oron", "Ione", "Ivar", "Fynn", "Aman", "Ivo", "Oran", "Wood", "Vien", "Witt", "Linn", "Wade", "July", "Edie", "Bess", "Wise", "Tyre", "Zela", "Zak", "Paz", "Jyri", "Kirk", "Evin", "Oz", "Nora", "Dan", "Yaco", "Isai", "Fink", "Bade", "Frye", "Ion", "Kwau", "Link", "Head", "Ivey", "Iser", "Fair", "Kura", "Watt", "Ira", "Lang", "Orso", "Keen", "Viv", "Uwe", "Matt", "Ziba", "Kay", "Jack", "Ray", "Noma", "Pete", "Jean", "Ulla", "Hunt", "Kuba", "Volf", "Orla", "Rhea", "Joe", "Buzz"}

                male2={"Ynez", "Usha", "Ladd", "Hurd", "Azia", "Aza", "Lamb", "Uta", "Isis", "Kya", "Dyna", "Oren", "Noll", "Baez", "Snow", "Dutt", "Lew", "Joan", "Judd", "Bob", "Ruth", "Saul", "Hood", "Ted", "Guy", "Bart", "Mill", "Anne", "Luke", "Joel", "Sam", "Bill", "Peg", "Hutt", "Kit", "Anna", "Lyly", "Mond", "Ella", "Davy", "Evan", "Maud", "Hope", "Jane", "Tout", "Lucy", "Buck", "Vogt", "Eva", "Roy", "Dora", "Bell", "Mike", "Lena", "Toby", "Tony", "Grey", "Rhys", "Hal", "Job", "Hugh", "Wat", "Emma", "Moll", "Lynd", "More", "Lily", "Meg", "Camp", "Josh", "Bray", "Wild", "Aly", "Ben", "Fast", "Hume", "Rusk", "Holt", "Bert", "Gus", "Beck", "Whit", "Rob", "Ann", "Zia", "Burt", "Isar", "Ulan", "Bale", "Ball", "Yale", "Noa", "Pace", "Zula", "Oro", "Orlo", "Nor", "Kern", "Noe", "Kusa", "Van", "Zach", "Epps", "Gyue", "Ugo", "Bush", "Zoie", "Nomi", "Evie", "Puro", "Nyle", "Yong", "Orin", "Dean", "Yara", "Fern", "Yuri", "Roe", "Vira", "Coy", "Zita", "Uru", "Jay", "Vina", "Udo", "Lind", "Xena", "Ives", "Funk", "Finn", "Vigo", "Nola", "Cain", "Fuji", "Penn", "Ever", "Byrd", "Orel", "Wolf", "Redd", "Hawk", "Mack", "Rex", "Zeke", "Zeb", "Udit", "Able", "Katz", "Tate", "Ivy", "Conn", "Ryne", "Ezra", "Peck", "Uva", "Nya", "Zero", "Nyx", "Rice", "Hall", "Gold", "Pack", "Laws", "Zada", "Iver", "Udi", "Farr", "Una", "Land", "Kyle", "Jim", "Mayo", "Ture", "Polk", "Day", "Yael", "Jone", "Yuki", "Isa", "Ute", "Gee", "Zaki", "Ezio", "Neal", "Poe", "Yuna", "Khan", "Quim", "Yena", "Norm", "Rae", "Ware", "Winn", "Ayn", "Frey", "Neil"}


                male3={"Pugh", "Owen", "Key", "Irie", "Kuno", "Best", "Nunn", "Uria", "Vida", "Kush", "Ula", "Bury", "Lynn", "Root", "Umar", "Adam", "Yann", "Pool", "Azin", "Tom", "Aziz", "Ipo", "Kurt", "Dunn", "Burn", "Page", "Hill", "Zade", "Back", "Oved", "Mary", "Ewe", "Irit", "Zora", "Dee", "Vlad", "Howe", "Ewa", "Webb", "Kumi", "Hull", "Gage", "Ling", "Ushi", "Knox", "Turi", "Vine", "Orr", "Nona", "Nori", "Urja", "Utt", "Otis", "Nick", "Law", "Mays", "Zoe", "Earl", "Eyad", "Pike", "Maye", "Vila", "Vera", "Zeki", "Otho", "Isi", "Kerr", "Gore", "Eyal", "Will", "Sims", "Juno", "Reed", "Lysa", "Marx", "Goff", "Tam", "Oral", "Hale", "Lay", "Addy", "Zoan", "Jay", "Azad", "Ayub", "Todd", "Ori", "Juta", "Troy", "Carr", "Ufer", "Rey", "Dick", "Kemp", "Reid", "Zeno", "Long", "Glen", "Zana", "Zoey", "Orly", "Ford", "Deal", "Dana", "Urie", "Gil", "Parr", "Nuri", "Nash", "Ursa", "Lyon", "Azar", "Odom", "Zale", "Gay", "Rosa", "Uba", "Iona", "Zain", "Cash", "Fuad", "Ivan", "Duff", "Zala", "Twin", "Dane", "Bain", "Kidd", "Alva", "Zax", "Noel", "Zoya", "Rose", "Umi", "Nell", "Noah", "Drew", "Fulk", "Baer", "Eddy", "Hess", "Zaid", "Even", "Macy", "Nova", "Zac", "Kaye", "Iola", "Cyle", "Voss", "Zev", "Ring", "Vito", "Hurt", "Yana", "Kuhn", "Daly", "Hahn", "Lane", "Yule", "Irin", "Rea", "June", "Tyla", "Ull", "Pope", "Kyra", "Iram", "Yami", "Levi", "Qara", "Keys", "Orsa", "Nur", "Zea", "Mead", "Ivor", "Hare", "Hay", "Babb", "Jo", "Pate", "Bach", "Noor", "Burl", "Unna", "Levy", "Vick", "Ozzy", "Weir", "Umay", "Case", "Noga", "Isha", "Paul", "Shaw"}
    end

    local function randRoleName()
           --roleName="克里斯来看看"
           --targetBoxLabel:setString(roleName)
           self.clickHereTipLabel:setVisible(false)
           local orderTb={}
           local maleT=deviceHelper:getRandom()
           if maleT<=33 then
               orderTb[1]=male1
               orderTb[2]=male2
               orderTb[3]=male3
           elseif  maleT>66 then
               orderTb[1]=male3
               orderTb[2]=male1
               orderTb[3]=male2
           else
               orderTb[1]=male2
               orderTb[2]=male3
               orderTb[3]=male1
           end

           local rand1=math.ceil(deviceHelper:getRandom()/100*SizeOfTable(male1))
           local rand2=math.ceil(deviceHelper:getRandom()/100*SizeOfTable(male1))
           local rand3=math.ceil(deviceHelper:getRandom()/100*SizeOfTable(male1))
           local realName=orderTb[1][rand1==0 and 1 or rand1]..orderTb[2][rand2==0 and 1 or rand2]..orderTb[3][rand3==0 and 1 or rand3]
           roleName=realName
           targetBoxLabel:setString(realName)
    end
    local helpmebtn=GetButtonItem("LoadingSelectServerBtn.png","LoadingSelectServerBtn_Down.png","LoadingSelectServerBtn.png",randRoleName,nil,getlocal("serverList"),25)
        helpmebtn:setOpacity(0)        
        helpmebtn:registerScriptTapHandler(randRoleName)
        local helpmeMenu=CCMenu:createWithItem(helpmebtn);
        helpmeMenu:setPosition(ccp(bgSp:getContentSize().width/2+170,160))
        helpmeMenu:setTouchPriority(-100);
        bgSp:addChild(helpmeMenu,1)
            
    randRoleName()
---这里结束
else
     local tipLabel=GetTTFLabel(getlocal("limitLength",{12}),26)
    tipLabel:setAnchorPoint(ccp(0.5,1))
    tipLabel:setPosition(ccp(bgSp:getContentSize().width/2,185))
    bgSp:addChild(tipLabel,2)
    tipLabel:setColor(G_ColorGreen)
end
    



    
    local function createRole()
        local hasEmjoy=G_checkEmjoy(roleName)
        if hasEmjoy==false then
            do return end
        end
        
        local count=G_utfstrlen(roleName,true)
        if  platCfg.platCfgKeyWord[G_curPlatName()]~=nil  then --设置屏蔽字
            if keyWordCfg:keyWordsJudge(roleName)==false then
                do
                    return
                end
            end
        end
        if G_match(roleName)~=nil then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alliance_illegalCharacters"),true,6,G_ColorRed)
            do 
                return
            end
        end
        print("roleName=",roleName)
        if string.find(roleName, ' ')~=nil then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("blankCharacter"),true,6,G_ColorRed)
            do 
                return
            end
        end
        
        local strFisrt=G_stringGetAt(roleName,0,1)
        if tonumber(strFisrt)~=nil then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("firstCharNoNum"),true,6,G_ColorRed)
            do 
                return
            end
        end

        if roleName=="" then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("nameNullCharacter"),true,6,G_ColorRed)
            do 
                return
            end
        end
        local countMax =12
        if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="ar" then
            countMax = 24
        end
        if count>countMax then

            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("namelengthwrong"),true,6,G_ColorRed)
        elseif count<3 then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("roleNameMinLen"),true,6,G_ColorRed)

        else
            local function serverUserSigupHandler(fn,data)
                  --local sData=G_Json.decode(data)
                  local result,sData=base:checkServerData(data,false)
                  if tonumber(sData.ret)>=0 and tonumber(sData.uid)>0 then  --登记角色名,选择头像成功
                        socketHelper:userLogin(callBackHandler,sData.uid)
                                  if G_curPlatName()=="15" and newGuidMgr:isNewGuiding()==false then
                                  local tmpTb={}
                                  tmpTb["action"]="firstGetUserName"
                                  local cjson=G_Json.encode(tmpTb)
                                  G_accessCPlusFunction(cjson)
                           end
                        local tmpTb={}
                        tmpTb["action"]="createRoleSuc"
                        local cjson=G_Json.encode(tmpTb)
                        G_accessCPlusFunction(cjson)

                  else
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("namehasbeenused"),true,6,G_ColorRed)
                        G_cancleLoginLoading() --注册角色名失败 取消loading
                  end
                  
            end
            G_showLoginLoading() --加loading
        socketHelper:userSigup(cuid,G_getTankUserName(),G_getTankUserPassWord(),roleName,roleType,serverUserSigupHandler)
        end
    end
    local menuItemCreate = GetButtonItem("loading_btn.png","loading_btn_down.png","loading_btn.png",createRole,nil,getlocal("createRole"),25);

    local createBtn = CCMenu:createWithItem(menuItemCreate)
    createBtn:setTouchPriority(-34)
    createBtn:setPosition(ccp(bgSp:getContentSize().width/2,95))
    bgSp:addChild(createBtn)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
end


function loginScene:showBindWhenLogin()
    if G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" then
      if  G_getTankIsguest()=="1" and playerVoApi:getPlayerLevel()>=30 then
        local zoneid = base.curZoneID
        local uid = playerVoApi:getUid()
        local key = "movga_showBindTips_"..zoneid.."_"..uid
        local localData=CCUserDefault:sharedUserDefault():getIntegerForKey(key)
        -- print("localData...",localData)
        if(localData~=nil and G_isToday(tonumber(localData))==true)then
          do return end
        end
        local function playerBindSrue()
            --弹出绑定账号面板
            --[[]require "luascript/script/game/scene/gamedialog/settingsDialog/settingsDialog"
            local td=settingsDialog:new()
            local tbArr={}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("options"),true,4)
            sceneGame:addChild(dialog,4)--]]
            local function bindCbackHandler(fn,fbid)
            end
            FBSdkHelper:bindAccout(bindCbackHandler)
         end
         smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,520),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("movga_bindTips"),nil,7,nil,playerBindSrue,nil,true)
         CCUserDefault:sharedUserDefault():setIntegerForKey(key,tostring(base.serverTime))
         CCUserDefault:sharedUserDefault():flush()
        end
      do return end 
    end
    if SizeOfTable(buildingVoApi:getBuildingVoByBtype(7))>0 and buildingVoApi:getBuildingVoByBtype(7)[1].level>=5 then
             --主基地大于5级,弹出绑定提示
             local function playerBindSrue()
                    --弹出绑定账号面板
                    require "luascript/script/game/scene/gamedialog/settingsDialog/settingsDialog"
                    local td=settingsDialog:new()
		            local tbArr={}
		            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("options"),true,4)
		            sceneGame:addChild(dialog,4)
             end
             if  G_getTankIsguest()=="1" then   
                 smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,460),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),playerBindSrue,getlocal("dialog_title_prompt"),getlocal("playerBindTips"),nil,7,kCCTextAlignmentLeft)
             end
     end

end

function loginScene:stopTick()
    
      if self.tickHandlerIndex~=-1 then
                CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.tickHandlerIndex)
                self.tickHandlerIndex=-1
      end
      
end

function loginScene:initTick()
      local function checkResponse()
                
               socketHelper:tick()
               if socketHelper2~=nil and socketHelper2.isConnected then
                     socketHelper2:tick()
               end
      end
      if self.tickHandlerIndex==-1 then
            self.tickHandlerIndex=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(checkResponse,0.1, false)
      end
end

function loginScene:enterServerInfo()
    
    local k1,k2=Split(self.curServerName,",")[1],Split(self.curServerName,",")[2]
    local serverData=serverCfg:getServerInfo(k1,k2)
    
    serverData.userip=CCUserDefault:sharedUserDefault():getStringForKey("customServer1")
    serverData.ip=CCUserDefault:sharedUserDefault():getStringForKey("customServer2")
    serverData.zoneid=tonumber(CCUserDefault:sharedUserDefault():getStringForKey("customServer3"))
    serverData.domain="/gucenter/"
    
     for k,v in pairs(serverCfg.allserver[k1]) do
            if v.name==k2 then
        serverCfg.allserver[k1][k].port=tonumber(CCUserDefault:sharedUserDefault():getStringForKey("customServer4"))
                serverCfg.allserver[k1][k].domain="/gucenter/"
                do
                    break
                end
            end
      end
      
      for k,v in pairs(serverCfg.allChatServer[k1]) do
            if v.name==k2 then
    serverCfg.allChatServer[k1][k].port=tonumber(CCUserDefault:sharedUserDefault():getStringForKey("customServer5"))
    serverCfg.allChatServer[k1][k].ip=serverData.ip
                do
                    break
                end
            end
      end

    

    
    local svrIP=Split(serverData.ip,",")[1]
    local userIP=serverData.userip
    serverCfg.baseUrl="http://"..userIP..serverData.domain
    serverCfg.statisticsUrl="http://"..svrIP..serverCfg.statisticsDir
        ---以下快用合并服到越狱，特殊处理
    if G_curPlatName()=="1" or G_curPlatName()=="42" then
        if tonumber(serverData.zoneid)>12 then
            serverCfg.statisticsUrl="http://tank-ky-web02.raysns.com"..serverCfg.statisticsDir
        end
    end
    ---以上快用合并服到越狱，特殊处理
    serverCfg.clientErrLogUrl="http://"..svrIP..serverCfg.clientErrLogDir
    serverCfg.feedPicUrl="http://"..userIP..serverCfg.feedPicDir
    serverCfg.feedGameUrl="http://"..userIP..serverCfg.feedGameDir
    
    serverCfg.payUrl="http://"..svrIP..serverCfg.payDir
       base.loginurl=serverData.loginurl
       base.serverIp=svrIP
       base.serverUserIp=userIP
    base.payurl=serverData.payurl
    base.orderurl=serverData.orderurl
    base.curZoneID=serverData.zoneid
    base.curOldZoneID=serverData.oldzoneid
    base.curCountry=k1
    base.curArea=k2

end

function loginScene:setToolBarStatus(isShow)
    local tmpTb={}
    tmpTb["action"]="setToolBar"
    tmpTb["parms"]={}
    tmpTb["parms"]["isShow"]=isShow
    local cjson=G_Json.encode(tmpTb)
    G_accessCPlusFunction(cjson)
end

function loginScene:showkakaoLoginScene()

    local showFlag=CCUserDefault:sharedUserDefault():getIntegerForKey("gameHasShown")
    
    print("showFlag....",showFlag)
    if(showFlag==0 or showFlag==nil)then
        self:showPlatSpecialPage()
        do return end
    end

end


function loginScene:showPlatSpecialPage()
	if(G_isKakao())then
			require "luascript/script/game/scene/scene/kakaoTermsDialog"
			kakaoDialog=kakaoTermsDialog:new()
			kakaoDialog:init(4,true)
	end
end

-- 根据开关加载图片资源
function loginScene:requireLua()
    if base.storyOptimizeSwitch == 1 or base.newGuidSwitch == 1 then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/optimize/storyOptimizeImage.plist")
    end
end

function loginScene:loginByRGameAccount()
    if G_checkRgameAccountValid(20, true, base.tmpUserName, base.tmpUserPassword) then
        G_showLoginLoading(10,true)
        G_rGameRebind(8,base.tmpUserName,base.tmpUserPassword)
    end
end

--显示历史账号下拉列表
function loginScene:showHistoryAccount(editBoxWidth, editBoxRightBottomPos, selectedCallback)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("start_use_img/start_use_img.plist")
    local function close()
        self.listLayer:removeFromParentAndCleanup(true)
        self.listLayer = nil
    end
    if self.listLayer then
        close()
    end
    local touchPriority = 120
    self.listLayer = CCLayer:create()
    local runningScene = CCDirector:sharedDirector():getRunningScene()
    runningScene:addChild(self.listLayer, 4)
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-touchPriority)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setAnchorPoint(ccp(0.5, 0.5))
    touchDialogBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    touchDialogBg:setOpacity(0)
    self.listLayer:addChild(touchDialogBg)
    
    local listBg = LuaCCScale9Sprite:createWithSpriteFrameName("loginScene_listBg.png", CCRect(174, 58, 2, 2), function()end)
    listBg:setContentSize(CCSizeMake(editBoxWidth, 220))
    listBg:setAnchorPoint(ccp(1, 1))
    listBg:setPosition(editBoxRightBottomPos.x, editBoxRightBottomPos.y + 20)
    listBg:setTouchPriority(-(touchPriority + 1))
    -- listBg:setBSwallowsTouches(false)
    self.listLayer:addChild(listBg)
    
    local accountList = G_getHistoryAccount()
    local accountListSize = SizeOfTable(accountList or {})
    local listSize = CCSizeMake(listBg:getContentSize().width - 6, listBg:getContentSize().height - 6)
    local listTv
    local function tvCallBack(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            return accountListSize
        elseif fn == "tableCellSizeForIndex" then
            return CCSizeMake(listSize.width, 60)
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            local cellW, cellH, index = listSize.width, 60, idx + 1
            local accountStr = accountList[index][1]
            local passwordStr = accountList[index][2]
            
            local clickSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()
                if listTv and listTv:getScrollEnable() == true and listTv:getIsScrolled() == false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    if type(selectedCallback) == "function" then
                        close()
                        selectedCallback({accountStr, passwordStr})
                    end
                end
            end)
            clickSp:setContentSize(CCSizeMake(cellW - 5, cellH - 5))
            clickSp:setPosition(cellW / 2, cellH / 2)
            clickSp:setTouchPriority(-(touchPriority + 1))
            clickSp:setOpacity(0)
            cell:addChild(clickSp)
            
            local accoutLb = GetTTFLabel(accountStr, 25)
            accoutLb:setAnchorPoint(ccp(0, 0.5))
            accoutLb:setPosition(10, cellH / 2)
            cell:addChild(accoutLb)
            
            local deleteSp = LuaCCSprite:createWithSpriteFrameName("newUI_deldel.png", function()
                if listTv and listTv:getScrollEnable() == true and listTv:getIsScrolled() == false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    table.remove(accountList, index)
                    accountListSize = SizeOfTable(accountList or {})
                    listTv:reloadData()
                    G_saveHistoryAccount(accountList, true)
                end
            end)
            deleteSp:setAnchorPoint(ccp(1, 0.5))
            deleteSp:setPosition(cellW - 15, cellH / 2)
            deleteSp:setTouchPriority(-(touchPriority + 1))
            cell:addChild(deleteSp)
            
            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    listTv = LuaCCTableView:createWithEventHandler(hd, listSize, nil)
    listTv:setPosition(ccp(3, 3))
    listTv:setTableViewTouchPriority(-(touchPriority + 2))
    listTv:setMaxDisToBottomOrTop(100)
    listBg:addChild(listTv)
end

-- 刷新服务器名称（只给鸿蒙ohos切换3k包使用）
function loginScene:refreshServerNameShow()
    local lastLoginSvr=CCUserDefault:sharedUserDefault():getStringForKey(tostring(G_local_lastLoginSvr))
    if lastLoginSvr=="" then
        self.curServerName=serverCfg:getBestServer(G_country)
    else
        if G_getServerCfgFromHttp ~= nil then
            G_getServerCfgFromHttp(false)
        end
        local lastLoginSvrInfo = Split(lastLoginSvr,",")
        if lastLoginSvrInfo and lastLoginSvrInfo[1] and lastLoginSvrInfo[2] then
            local curArea=lastLoginSvrInfo[1]
            local curAreaServer=lastLoginSvrInfo[2]
            if serverCfg:checkServerValid(curArea,curAreaServer)==false then
                self.curServerName=serverCfg:getBestServer(G_country)
            else
                self.curServerName=lastLoginSvr
            end
        end
    end
    self:refreshServerInfo()
end

function loginScene:refreshServerInfo()
    if self.curServerName ~= nil and self.curServerName ~= "" then
        base.curServerCfgName=self.curServerName
        ----记录当前选择的服务器的zoneID
        print("优先的服务器",self.curServerName)
        local k1,k2=Split(self.curServerName,",")[1],Split(self.curServerName,",")[2]
        local serverData=serverCfg:getServerInfo(k1,k2)
        local svrIP=Split(serverData.ip,",")[1]
        local userIP=serverData.userip
        serverCfg.baseUrl="http://"..userIP..serverData.domain
        serverCfg.statisticsUrl="http://"..svrIP..serverCfg.statisticsDir
        serverCfg.clientErrLogUrl="http://"..svrIP..serverCfg.clientErrLogDir
        serverCfg.feedPicUrl="http://"..userIP..serverCfg.feedPicDir
        serverCfg.feedGameUrl="http://"..userIP..serverCfg.feedGameDir
        serverCfg.payUrl="http://"..svrIP..serverCfg.payDir
        base.loginurl=serverData.loginurl
        base.serverIp=svrIP
        base.serverUserIp=userIP
        base.payurl=serverData.payurl
        base.orderurl=serverData.orderurl
        base.curZoneID=serverData.zoneid
        base.curOldZoneID=serverData.oldzoneid
        base.curCountry=k1
        base.curArea=k2
        base.curZoneServerName=GetServerName(Split(self.curServerName,",")[2])

        if G_isNull(self.labelSvrName) == false then
            self.labelSvrName:setString(getlocal("server",{base.curZoneServerName}))
        end
    end
end