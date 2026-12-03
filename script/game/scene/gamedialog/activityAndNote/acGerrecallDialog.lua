acGerrecallDialog=commonDialog:new()

function acGerrecallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acGerrecallDialog:showDialog(layerNum)
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.gerrecall then
            acGerrecallVoApi:updata(sData.data.gerrecall)

            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/daily_task_image_2016.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acWsjkh.plist")
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acGerrecall.plist")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

            local openDialog=acGerrecallDialog:new()
            local vd = openDialog:init("panelBg.png",true,CCSizeMake(540,820),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,"",true,layerNum);
            sceneGame:addChild(vd,layerNum)
        end
    end

    socketHelper:gerrecall_refresh(realSwitchSubTab)
end

function acGerrecallDialog:show()
    local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    local function callBack()
        base:cancleWait()

        -- show的动画完成后，需要执行的代码
        if self and self.showCompleted then
            self:showCompleted()
        end
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    local callFunc=CCCallFunc:create(callBack)
    local acArr = CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function acGerrecallDialog:initTableView()

    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-2)
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setOpacity(220)
    blackBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(blackBkg)

    self.bkgW=580
    self.bkgH=820
    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_dialog_bkg.png",CCRect(20, 469, 1, 1),function()end)
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setContentSize(CCSizeMake(self.bkgW,self.bkgH))
    bkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    self.bgLayer:addChild(bkg)

    self.bkg=bkg

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.bgLayer:setOpacity(0)
    self.closeBtn:setOpacity(0)
    self.titleLabel:setString("")

    local tlb = GetTTFLabel(getlocal("ac_movgazh1_title"),G_mainTitleSize)
    tlb:setAnchorPoint(ccp(0.5,1))
    tlb:setPosition(ccp(self.bkgW*0.5,self.bkgH-10))
    tlb:setColor(ccc3(101,227,254))
    self.bkg:addChild(tlb)

    local function cfun()
        self:close()
    end
    local cBtnItem=GetButtonItem("acGerrecall_close.png","acGerrecall_closeDown.png","acGerrecall_closeDown.png",cfun)
    cBtnItem:setAnchorPoint(ccp(1,1))
    local cBtn = CCMenu:createWithItem(cBtnItem)
    cBtn:setPosition(self.bkgW-5,self.bkgH-2)
    cBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg:addChild(cBtn,2)

    local logoSp = CCSprite:createWithSpriteFrameName("acGerrecall_logo.png")
    logoSp:setAnchorPoint(ccp(0,1))
    logoSp:setPosition(ccp(5, self.bkgH-70))
    bkg:addChild(logoSp)

    self:initTitle()

    return self.bgLayer
end

function acGerrecallDialog:initTitle()
    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setPosition(ccp(self.bkgW*0.5, self.bkgH -60))
    self.bkg:addChild(timeTime,3)
    local vo = acGerrecallVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.et)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), self.bkgH - 85)
      self.bkg:addChild(timeLb,3)
      -- timeLb:setColor(ccc3(243,209,92))
    end

    local desLabel,llb = G_LabelTableView(CCSizeMake(380,55),getlocal("ac_movgazh1_desc"),22,kCCTextAlignmentLeft)
    llb:setColor(ccc3(101,227,254))
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    -- desLabel:setAnchorPoint(ccp(0,0.5))
    desLabel:setPosition(ccp((self.bkgW-380)*0.5+10, self.bkgH-166))
    self.bkg:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_movgazh1_info2"),"\n",getlocal("ac_movgazh1_info1",{vo.timeLimit}),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(self.bkgW - 50, self.bkgH - 110))
    self.bkg:addChild(menuDesc,1)

    local sy=self.bkgH-180
    self:addTextField(vo.ic,sy)
    sy=sy-120

    --xxxxx
    -- local lbStr1=getlocal("ac_movgazh1_lb2",{#vo.us})
    -- self:initOther(lbStr1,vo.callList1,#vo.us,vo.h1,sy)
    -- sy=sy-180
    -- local lbStr2=getlocal("ac_movgazh1_lb3",{vo.gem1})
    -- self:initOther(lbStr2,vo.callList2,vo.gem1,vo.h2,sy)

    local function callBack2(...)
      return self:eventHandler2(...)
    end
    local hd2= LuaEventHandler:createHandler(callBack2)
    self.tv2=LuaCCTableView:createWithEventHandler(hd2,CCSizeMake(self.bkgW,300),nil)
    self.tv2:setAnchorPoint(ccp(0,0))
    self.tv2:setPosition(ccp(0,sy-300))
    self.bkg:addChild(self.tv2)

    sy=sy-310
    self.cellH=60
    self.cellLen=#vo.us
    local listBkg=LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_title_bkg1.png",CCRect(15, 15, 1, 1),function () end)
    listBkg:setAnchorPoint(ccp(0.5,1))
    listBkg:setContentSize(CCSizeMake(self.bkgW-20,40))
    listBkg:setPosition(ccp(self.bkgW*0.5,sy))
    self.bkg:addChild(listBkg)

    local listLb=GetTTFLabel(getlocal("ac_movgazh1_lb4"),G_getLS(25,20))
    listLb:setAnchorPoint(ccp(0.5,0.5))
    listLb:setPosition(listBkg:getContentSize().width*0.5,listBkg:getContentSize().height*0.5)
    listBkg:addChild(listLb)

    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bkgW,sy-50),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,5))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bkg:addChild(self.tv)
end

function acGerrecallDialog:addTextField(text,sy)
    local titleBkg = LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_title_bkg1.png",CCRect(20, 20, 1, 1),function()end)
    titleBkg:setAnchorPoint(ccp(0.5,1))
    titleBkg:setContentSize(CCSizeMake(self.bkgW-20,40))
    titleBkg:setPosition(ccp(self.bkgW*0.5,sy))
    self.bkg:addChild(titleBkg)

    local titleLb=GetTTFLabel(getlocal("ac_movgazh1_lb5"),G_getLS(25,20))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setColor(ccc3(254,246,206))
    titleLb:setPosition(titleBkg:getContentSize().width*0.5,titleBkg:getContentSize().height*0.5)
    titleBkg:addChild(titleLb)

    local editTargetBox=LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_txt_bkg.png",CCRect(50,24,1,1),function()end)
    editTargetBox:setContentSize(CCSizeMake(150, 48))
    editTargetBox:setIsSallow(false)
    editTargetBox:setTouchPriority(-(self.layerNum-1)*20-4)
    editTargetBox:setPosition(ccp(200, sy-80))
    local targetBoxLabel=GetTTFLabel(text or "",25)
    targetBoxLabel:setAnchorPoint(ccp(0.5,0.5))
    targetBoxLabel:setPosition(ccp(editTargetBox:getContentSize().width*0.5,editTargetBox:getContentSize().height/2))
    local customEditBox=customEditBoxForShip:new()
    local length=20
    customEditBox:init(editTargetBox,targetBoxLabel,"acGerrecall_txt_bkg.png",nil,-(self.layerNum-1)*20-4,length,function()end,nil,nil)
    self.bkg:addChild(editTargetBox,2)
    self.inputLb=targetBoxLabel

    local function clkHandler()
        self:showSendPanel()
    end
    local oneCostBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",clkHandler,6,getlocal("ac_movgazh1_sendBtnLb"),22,7)
    oneCostBtn:setAnchorPoint(ccp(0,0.5))
    oneCostBtn:setScale(0.8)
    local oneCostMenu=CCMenu:createWithItem(oneCostBtn)
    oneCostMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    oneCostMenu:setPosition(ccp(330,sy-80))
    self.bkg:addChild(oneCostMenu)
end

function acGerrecallDialog:showSendPanel()
    local vo=acGerrecallVoApi:getAcVo()
    local function clkHandler()
        if self.sendPanel then
            self.sendPanel:removeFromParentAndCleanup(true)
            self.sendPanel=nil
        end
        if self.sendBkg then
            self.sendBkg:removeFromParentAndCleanup(true)
            self.sendBkg=nil
        end
    end
    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),clkHandler)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-22)
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(blackBkg,20)
    self.sendBkg=blackBkg

    local bkgW=500
    local bkgH=200
    local sendPanel=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(15, 15, 1, 1),function () end)
    sendPanel:setContentSize(CCSizeMake(bkgW,bkgH))
    sendPanel:setAnchorPoint(ccp(0.5,0.5))
    sendPanel:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    sendPanel:setTouchPriority(-(self.layerNum-1)*20-30)
    self.bgLayer:addChild(sendPanel,22)
    self.sendPanel=sendPanel

    local endStrTb={
                    ".", " .", "  .",
                    "~", " ~", "  ~",
                    "!", " !", "  !",
                    "!!", " !!", "  !!",
                    "!!!", " !!!", "  !!!",
                    }
    local function clkHandler1()
        local mathNum=math.random(1,3*5)
        local mathStr=endStrTb[mathNum]
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ar" then
            mathStr="!"
        end
        local sendStr=getlocal("ac_movgazh1_sendContent",{vo.ic})..mathStr
        local sender=playerVoApi:getUid()
        local senderName=playerVoApi:getPlayerName()
        local params = playerVoApi:getPlayerDataForChatMsg(1,1,sendStr)
        chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_movgazh1_sendSuccess"),28)
        clkHandler()
    end
    local sjBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",clkHandler1,6,getlocal("ac_movgazh1_sendBtnLb_sj"),22,7)
    sjBtn:setAnchorPoint(ccp(0.5,0.5))
    sjBtn:setScale(0.8)
    local sjMenu=CCMenu:createWithItem(sjBtn)
    sjMenu:setTouchPriority(-(self.layerNum-1)*20-40)
    sjMenu:setPosition(ccp(bkgW*0.2,bkgH*0.5))
    sendPanel:addChild(sjMenu)

    local function clkHandler2()
        local aid=playerVoApi:getPlayerAid()
        if aid==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_anniversary2_text2_4"),28)
            do return end
        end
         local mathNum=math.random(1,3*5)
        local mathStr=endStrTb[mathNum]
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ar" then
            mathStr="!"
        end
        local sendStr=getlocal("ac_movgazh1_sendContent",{vo.ic})..mathStr
        local sender=playerVoApi:getUid()
        local senderName=playerVoApi:getPlayerName()
        local params = playerVoApi:getPlayerDataForChatMsg(3,1,sendStr)
        chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_movgazh1_sendSuccess"),28)
        clkHandler()
    end
    local jtBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",clkHandler2,6,getlocal("ac_movgazh1_sendBtnLb_jt"),22,7)
    jtBtn:setAnchorPoint(ccp(0.5,0.5))
    jtBtn:setScale(0.8)
    local jtMenu=CCMenu:createWithItem(jtBtn)
    jtMenu:setTouchPriority(-(self.layerNum-1)*20-40)
    jtMenu:setPosition(ccp(bkgW*0.8,bkgH*0.5))
    sendPanel:addChild(jtMenu)

    local function clkHandler3()
        local sendStr=getlocal("ac_movgazh1_sendContent",{vo.zhMa})
        if  FBSdkHelper~=nil then
            local function sendFeedCallback()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_movgazh1_sendSuccess"),28)
            end
            local title=platFormCfg.feedTitle
            if type(title)==type(table) then
                 title=title[G_getCurChoseLanguage()]
            end
            local url="https://www.facebook.com/681743588593889/posts/1459729640795276/"
            if G_getCurChoseLanguage()=="de" then
                url="https://www.facebook.com/681743588593889/posts/1459729640795276/"
            elseif G_getCurChoseLanguage()=="nl" then
                url="https://www.facebook.com/1674104659518613/posts/2057787137817028/"
            elseif G_getCurChoseLanguage()=="es" then
                url="https://www.facebook.com/150670199054334/posts/232521550869198/"
            elseif G_getCurChoseLanguage()=="en" then
                url="https://www.facebook.com/1031621846888283/posts/1855569494493510/"
            elseif G_getCurChoseLanguage()=="fr" then
                url="https://www.facebook.com/326970364318662/posts/711577712524590/"
            end
            local content=sendStr
            local gameUrl=url
            local picUrl=serverCfg.feedPicUrl.."feed1.png?tt="..math.random(1,10000)
            FBSdkHelper:postFeed(title,content,G_getIsMustHttps(gameUrl),G_getIsMustHttps(picUrl),sendFeedCallback)
        end
        clkHandler()
    end
    local fbBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",clkHandler3,6,getlocal("ac_movgazh1_sendBtnLb_fb"),22,7)
    fbBtn:setAnchorPoint(ccp(0.5,0.5))
    fbBtn:setScale(0.8)
    local fbMenu=CCMenu:createWithItem(fbBtn)
    fbMenu:setTouchPriority(-(self.layerNum-1)*20-40)
    fbMenu:setPosition(ccp(bkgW*0.5,bkgH*0.5))
    sendPanel:addChild(fbMenu)

    if G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" then
        fbBtn:setVisible(true)
    else
        fbBtn:setVisible(false)
    end
end

function acGerrecallDialog:eventHandler2(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 2
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(self.bkgW,150)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acGerrecallVoApi:getAcVo()
    if idx==0 then
        local lbStr1=getlocal("ac_movgazh1_lb2",{#vo.us})
        self:initProgress(cell,lbStr1,vo.callList1,#vo.us,vo.h1,true)
    else
        local lbStr2=getlocal("ac_movgazh1_lb3",{vo.gem1})
        self:initProgress(cell,lbStr2,vo.callList2,vo.gem1,vo.h2,false)
    end

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acGerrecallDialog:initProgress(cell,titleStr,dataTb,curJifen,drawTb,isOne)
    local vo=acGerrecallVoApi:getAcVo()
    local bkgW=self.bkgW-20
    local bkgH=145
    local bkg=LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_title_bkg1.png",CCRect(15, 15, 1, 1),function () end)
    bkg:setContentSize(CCSizeMake(bkgW,40))
    bkg:setAnchorPoint(ccp(0.5,1))
    bkg:setPosition(ccp(bkgW*0.5+5,bkgH))
    bkg:setTouchPriority(-(self.layerNum-1)*20-1)
    cell:addChild(bkg)

    local tlb = GetTTFLabel(titleStr,G_getLS(25,18))
    tlb:setAnchorPoint(ccp(0.5,0.5))
    tlb:setPosition(ccp(bkgW*0.5,20))
    bkg:addChild(tlb)

    local percentStr=""
    local totalNum = dataTb[#dataTb].num
    AddProgramTimer(cell,ccp(bkgW*0.5+5,25),11,12,percentStr,"acWsjkh_proBkg.jpg","acWsjkh_pro.jpg",13,1,1)
    local timerSpriteLv=cell:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    local timerSpriteBg=cell:getChildByTag(13)
    timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")

    local totalWidth=timerSpriteBg:getContentSize().width
    local totalHeight=timerSpriteBg:getContentSize().height
    timerSpriteBg:setScale(0.9)
    timerSpriteLv:setScale(0.9)

    local per=0
    local width1=100/(#dataTb-1)
    for k,v in pairs(dataTb) do
        local preNum=dataTb[k-1] and dataTb[k-1].num or 0
        if curJifen<v.num then
            if k==1 then
                per=0
            else
                per=(k-2)*width1+(curJifen-preNum)/(v.num-preNum)*width1
            end
            break
        end
    end
    timerSpriteLv:setPercentage(per)

    -- 每一段进度值
    for k,v in pairs(dataTb) do
        local w2=1/(#dataTb-1)
        local sx = (k-1)*w2*totalWidth
        local keDuLb=GetTTFLabel(v.num,22)
        keDuLb:setAnchorPoint(ccp(0.5,1))
        keDuLb:setPosition(sx,80)
        timerSpriteLv:addChild(keDuLb)

        local function clickBoxHandler(tag,object)  
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if curJifen>=dataTb[tag].num and drawTb[tag]==0 then
                local function callFun(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.gerrecall then
                        acGerrecallVoApi:updata(sData.data.gerrecall) 
                        FormatItem2(sData.data.gerrecall.reward,true,true)
                        self:updateUI()
                    end
                end
                if isOne then
                    socketHelper:gerrecall_hyreward(tag,callFun)
                else
                    socketHelper:gerrecall_hycharge(tag,callFun)
                end
            else
                local reward={dataTb[tag].reward}
                local titleStr=getlocal("activity_openyear_baoxiang" .. k)
                local desStr=getlocal("activity_openyear_allreward_des")
                local titleColor
                if k==1 then
                    titleColor=G_ColorWhite
                elseif k==2 then
                    titleColor=G_ColorGreen
                elseif k==3 then
                    titleColor=G_ColorBlue
                elseif k==4 then
                    titleColor=G_ColorPurple
                elseif k==5 then
                    titleColor=G_ColorOrange
                end
                require "luascript/script/game/gamemodel/activity/acOpenyearVoApi"
                acOpenyearVoApi:showRewardKu(titleStr,self.layerNum,reward,desStr,titleColor)
            end
        end

        local boxSpStr="daily_active_box_"..k..".png"
        local boxSp=GetButtonItem(boxSpStr,boxSpStr,boxSpStr,clickBoxHandler,k,nil,0)
        boxSp:setAnchorPoint(ccp(0.5,0.5))
        local boxBtn=CCMenu:createWithItem(boxSp)
        boxBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        boxBtn:setPosition(ccp(sx,12))
        timerSpriteLv:addChild(boxBtn,2)
        boxSp:setScale(0.8)

        if curJifen<v.num then--积分不够
            -- boxSp:setEnabled(false)
        elseif drawTb[k]==1 then--领过了
            local lbBg=LuaCCScale9Sprite:createWithSpriteFrameName("acGerrecall_box_draw_bkg.png",CCRect(20, 20, 1, 1),function ()end)
            lbBg:setPosition(sx,12)
            timerSpriteLv:addChild(lbBg,4)
            lbBg:setScale(1.2)

            local hasRewardLb=GetTTFLabel(getlocal("activity_hadReward"),G_getLS(20,16))
            hasRewardLb:setPosition(sx,12)
            timerSpriteLv:addChild(hasRewardLb,5)
        else
            local lightSp = CCSprite:createWithSpriteFrameName("acWsjkh_box_bkg.png")
              lightSp:setPosition(sx,boxBtn:getPositionY())
              lightSp:setAnchorPoint(ccp(0.5,0.5))
              lightSp:setScale(0.8)
              timerSpriteLv:addChild(lightSp)

            local time = 0.5--0.07
            local rotate1=CCRotateTo:create(time, 180)
            local rotate2=CCRotateTo:create(time, 360)
            local acArr=CCArray:create()
            acArr:addObject(rotate1)
            acArr:addObject(rotate2)
            local seq=CCSequence:create(acArr)
            local repeatForever=CCRepeatForever:create(seq)
            lightSp:runAction(repeatForever)
        end
      
    end
end

function acGerrecallDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.cellLen
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(self.bkgW,self.cellH)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local bkgH=self.cellH
    local bkg=CCSprite:createWithSpriteFrameName("acGerrecall_line.png")
    bkg:setAnchorPoint(ccp(0.5,0))
    bkg:setPosition(ccp(self.bkgW*0.5,0))
    cell:addChild(bkg)

    local vo=acGerrecallVoApi:getAcVo()
    local cfg=vo.us[idx+1]
    local sx=-1*(self.bkgW-bkg:getContentSize().width)*0.5

    local NOLb=GetTTFLabel(getlocal("ac_movgazh1_lb1",{idx+1}),25)
    NOLb:setAnchorPoint(ccp(0,0.5))
    NOLb:setPosition(sx+20,bkgH*0.5)
    bkg:addChild(NOLb)

    local nameLb=GetTTFLabel(cfg[1],25)
    nameLb:setAnchorPoint(ccp(0,0.5))
    nameLb:setPosition(sx+120,bkgH*0.5)
    bkg:addChild(nameLb)

    local LVLb=GetTTFLabel(cfg[2],25)
    LVLb:setAnchorPoint(ccp(0,0.5))
    LVLb:setPosition(sx+380,bkgH*0.5)
    bkg:addChild(LVLb)

    local SLb=GetTTFLabel(cfg[3],25)
    SLb:setAnchorPoint(ccp(0,0.5))
    SLb:setPosition(sx+460,bkgH*0.5)
    bkg:addChild(SLb)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acGerrecallDialog:updateUI()
    if self.tv then
        self.tv:reloadData()
    end
    if self.tv2 then
        self.tv2:reloadData()
    end
end

function acGerrecallDialog:tick()
    local vo=acGerrecallVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end
end

function acGerrecallDialog:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acWsjkh.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/acGerrecall.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acGerrecall.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end





