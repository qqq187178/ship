acJjhdTab1=commonDialog:new()

function acJjhdTab1:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self
    self.award={}

	return nc
end	

function acJjhdTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initView()
    return self.bgLayer
end

function acJjhdTab1:eventHandler(handler,fn,idx,cel)
    local cellHeght=70
    -- local iconScale=0.45
    if G_isIphone5()==true or G_isIphoneX() == true then
        cellHeght=70
        -- iconScale=0.45
    end
  local showList=FormatItem(acJjhdVoApi:getAcVo().showList,nil,true)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(showList)
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(cellHeght+5,cellHeght)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local flashNum=acJjhdVoApi:getAcVo().flash[idx+1]
    local award = showList[idx+1]
    local icon
    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    icon,iconScale=G_getItemIcon(award,cellHeght-5,true,self.layerNum,checkTvScroll,self.tv)
    icon:setTouchPriority(-(self.layerNum-1)*20-5)
    icon:setAnchorPoint(ccp(0,0))
    icon:setPosition(10,2)
    cell:addChild(icon)
    -- G_addRectFlicker2(icon,1,1,flashNum,"b",nil,10)

    local numLabel=GetTTFLabel("x"..award.num,18/iconScale)
    numLabel:setAnchorPoint(ccp(1,0))
    numLabel:setPosition(icon:getContentSize().width-10,-5)
    icon:addChild(numLabel,1)
    -- numLabel:setScale(1/iconScale)
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acJjhdTab1:initRewardShow()
    local addH=0
    if G_isIphone5()==true or G_isIphoneX() == true then
        -- addH=35
    end
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("openYear_top_bkg.png",CCRect(25,25,10,10),function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,130+addH))
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(30,G_VisibleSizeHeight-410))
    self.bgLayer:addChild(backSprie)
    backSprie:setOpacity(0)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(backSprie:getContentSize().width-20,75+addH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(10,0))
    self.tv:setMaxDisToBottomOrTop(120)
    backSprie:addChild(self.tv,2)

    local blueBgSp=CCSprite:createWithSpriteFrameName("openYear_title_bkg.png")
    blueBgSp:setAnchorPoint(ccp(0.5,1))
    backSprie:addChild(blueBgSp)
    blueBgSp:setPosition(ccp(backSprie:getContentSize().width*0.5,backSprie:getContentSize().height-5))
    blueBgSp:setOpacity(0)

    local awardLb=GetTTFLabel(getlocal("ac_jjhd_award"),25)
    awardLb:setAnchorPoint(ccp(0.5,0.5))
    awardLb:setPosition(ccp(blueBgSp:getContentSize().width*0.5,blueBgSp:getContentSize().height*0.5))
    awardLb:setColor(G_ColorYellowPro)
    blueBgSp:addChild(awardLb)
end

function acJjhdTab1:initView()
    self:initRewardShow()
    local acVo=acJjhdVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local xxBkg =CCSprite:create("public/acJjhd_upBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    xxBkg:setAnchorPoint(ccp(0.5,1))
    -- xxBkg:setScaleY((G_VisibleSizeHeight-190)/xxBkg:getContentSize().height)
    xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-158))
    self.bgLayer:addChild(xxBkg,-2)

    local function touchDialog()
        if(next(self.award)~=nil)then
            PlayEffect(audioCfg.mouseClick)
            print("跳过动画")
            self.shipBg:stopAllActions()
            self.bgLayer:stopAllActions()
            local function btnEnableDelay()
                self.multiCostBtn:setEnabled(true)
                self.oneCostBtn:setEnabled(true)
            end
            local delay=CCDelayTime:create(1.5)
            local callFunc2=CCCallFuncN:create(btnEnableDelay)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(callFunc2)
            local seq=CCSequence:create(acArr)
            self.bgLayer:runAction(seq)
            
            G_showRewardTip(self.award,true)
            self:updateUI()
            self:initShips()
            self.award={}
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setIsSallow(false) -- 点击事件透下去
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(touchDialogBg,10)

    local acVo=acJjhdVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(getlocal("activity_timeLabel")..timeStr,20)
    messageLabel:setAnchorPoint(ccp(0,1))
    messageLabel:setPosition(ccp(35, G_VisibleSizeHeight-175))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setColor(ccc3(243,209,92))
    
    local desTv,desLabel=G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-90-50,50),getlocal("ac_jjhd_desc"),20,kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(35,G_VisibleSizeHeight-250))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setColor(ccc3(254,246,206))

    local function touch(tag,object)
        PlayEffect(audioCfg.mouseClick)
        local tabStr={}
        if base.harmonyversion==1 then
            local rewardData = G_getShenHeAward(acJjhdVoApi.name)
            local reward = FormatItem(rewardData)[1]
            tabStr={" ",getlocal("sh_ac_jjhd_notice7")," ",getlocal("sh_ac_jjhd_notice6")," ",getlocal("sh_ac_jjhd_notice5")," ",getlocal("sh_ac_jjhd_notice4")," ",getlocal("sh_ac_jjhd_notice3")," ",getlocal("sh_ac_jjhd_notice2",{reward.name})," ",getlocal("sh_ac_jjhd_notice1",{reward.name})," "}
        else
            tabStr={" ",getlocal("ac_jjhd_notice6")," ",getlocal("ac_jjhd_notice5")," ",getlocal("ac_jjhd_notice4")," ",getlocal("ac_jjhd_notice3")," ",getlocal("ac_jjhd_notice2")," ",getlocal("ac_jjhd_notice1")," "}
        end
        local tabColor={nil, nil, nil, nil, nil,nil, nil,nil,nil}      
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,20,tabColor,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-60,G_VisibleSizeHeight-195))
    self.bgLayer:addChild(menuDesc)

    local pointLabel=GetTTFLabel(getlocal("ac_jjhd_point",{acVo.s}),18)
    pointLabel:setAnchorPoint(ccp(1,0.5))
    pointLabel:setPosition(ccp(G_VisibleSizeWidth-35, G_VisibleSizeHeight-440))
    self.bgLayer:addChild(pointLabel)
    pointLabel:setColor(ccc3(103,237,113))
    self.pointLabel=pointLabel

    local line1=CCSprite:createWithSpriteFrameName("acJjhd_line.png")
    line1:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(line1)
    line1:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-422))
    local line2=CCSprite:createWithSpriteFrameName("acJjhd_line.png")
    line2:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(line2)
    line2:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-806-yPosOffset))

    local sight=CCSprite:createWithSpriteFrameName("acJjhd_sight.png")
    sight:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(sight,12)
    sight:setPosition(ccp(200,G_VisibleSizeHeight-600-yPosOffset/2))

    local frame=CCSprite:createWithSpriteFrameName("acJjhd_frame.png")
    frame:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(frame,13)
    frame:setPosition(ccp(200,G_VisibleSizeHeight-600-yPosOffset/2))

    -- 裁切节点
    local clipper=CCClippingNode:create()
    clipper:setAnchorPoint(ccp(0.5,0.5))
    clipper:setInverted(false)
    -- local stencilLeft=CCDrawNode:getAPolygon(CCSizeMake(panelLineBg1:getContentSize().width-16,panelLineBg1:getContentSize().height-16), 1 , 1)
    clipper:setStencil(sight) --遮罩
    clipper:setPosition(ccp(0,0))
    self.bgLayer:addChild(clipper,11)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local shipBg=CCSprite:create("public/epichero_bkg1.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    shipBg:setAnchorPoint(ccp(0.5,0.5))
    shipBg:setPosition(ccp(200,G_VisibleSizeHeight-600-yPosOffset/2))
    clipper:addChild(shipBg)

    local shipBgLayer=CCSprite:create("public/epichero_bkg1.jpg")
    clipper:addChild(shipBgLayer)
    shipBgLayer:setPosition(ccp(200,G_VisibleSizeHeight-600-yPosOffset/2))
    shipBgLayer:setOpacity(0)
    self.shipBg = shipBgLayer

    local targetLb=GetTTFLabel(getlocal("ac_jjhd_target"),24)
    targetLb:setAnchorPoint(ccp(0.5,0.5))
    targetLb:setPosition(ccp(495, G_VisibleSizeHeight-490-yPosOffset/2*0.5))
    self.bgLayer:addChild(targetLb)
    targetLb:setColor(G_ColorYellowPro)

    local targetBg=CCSprite:createWithSpriteFrameName("acJjhd_targetBg.png")
    targetBg:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(targetBg)
    targetBg:setPosition(ccp(495,G_VisibleSizeHeight-575-yPosOffset/2*0.5))
    self.targetBg=targetBg

    local oneGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(175,G_VisibleSizeHeight-832-yPosOffset))
    
    local oneCostLb=GetTTFLabel(tostring(acVo.cost1),22)
    oneCostLb:setAnchorPoint(ccp(0,0.5))
    oneCostLb:setColor(ccc3(255,255,255))
    self.bgLayer:addChild(oneCostLb)
    oneCostLb:setPosition(ccp(175,G_VisibleSizeHeight-832-yPosOffset))
    self.oneCostLb=oneCostLb

    local function oneCost()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function jjhdLottery()
            local free = 0
            if(acJjhdVoApi:isFree()==true)then
                free = 1
            end
            local function jjhdLotteryCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"jjhdLotteryCallback")
                if ret==true then
                    acVo:updateSpecialData(sData.data.jjhd)
                    self.award={}
                    if base.harmonyversion==1 and sData.data.jjhd.hReward then
                        local rd=FormatItem(sData.data.jjhd.hReward[1])[1]
                        table.insert(self.award,rd)
                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                    end
                    for k,v in pairs(sData.data.jjhd.allreward) do
                        local obj=FormatItem(v)[1]
                        table.insert(self.award,obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                    end
                    local function playCallback()
                        local function btnEnableDelay()
                            self.multiCostBtn:setEnabled(true)
                            self.oneCostBtn:setEnabled(true)
                        end
                        local delay=CCDelayTime:create(1.5)
                        local callFunc2=CCCallFuncN:create(btnEnableDelay)
                        local acArr=CCArray:create()
                        acArr:addObject(delay)
                        acArr:addObject(callFunc2)
                        local seq=CCSequence:create(acArr)
                        self.bgLayer:runAction(seq)
                        
                        G_showRewardTip(self.award,true)
                        self:updateUI()
                        self:initShips()
                        self.award={}
                    end

                    if(free==0)then
                        playerVoApi:setGems(playerVoApi:getGems()-acVo.cost1)
                    end
                    self:playLottery(sData.data.jjhd.spflag,playCallback)
                end
            end
            socketHelper:jjhd_lottery(1,free,jjhdLotteryCallback)
        end

        local function buyGems()
            if G_checkClickEnable()==false then
                do
                    return
                end
            end
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end

        local function touchBuy()
            jjhdLottery()
        end

        if playerVo.gems<tonumber(acVo.cost1) and acJjhdVoApi:isFree()==false then
            local num=tonumber(acVo.cost1)-playerVo.gems
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(acVo.cost1),playerVo.gems,num}),nil,self.layerNum+1)
        -- elseif tonumber(acVo.cost1) > 0 then
        --     local smallD=smallDialog:new()
        --     smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("activity_slotMachine_getTip",{tonumber(acVo.cost1)}),nil,self.layerNum+1)
        else--[[if tonumber(acVo.cost1) == 0 then]]
            touchBuy()
        end
    end  
    local oneCostBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",oneCost,6,getlocal("ac_jjhd_one"),22,7)
    oneCostBtn:setAnchorPoint(ccp(0.5,0.5))
    self.oneCostBtn=oneCostBtn
    local oneCostMenu=CCMenu:createWithItem(oneCostBtn)
    oneCostMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    oneCostMenu:setPosition(ccp(170,G_VisibleSizeHeight-882-yPosOffset))
    self.bgLayer:addChild(oneCostMenu)

    local tenGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(tenGemsSp)
    tenGemsSp:setPosition(ccp(470,G_VisibleSizeHeight-832-yPosOffset))
    
    local tenCostLb=GetTTFLabel(tostring(acVo.cost2),22)
    tenCostLb:setAnchorPoint(ccp(0,0.5))
    tenCostLb:setColor(ccc3(255,255,255))
    self.bgLayer:addChild(tenCostLb)
    tenCostLb:setPosition(ccp(470,G_VisibleSizeHeight-832-yPosOffset))
    self.tenCostLb=tenCostLb

    local function multiCost()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function jjhdLottery()
            local function jjhdLotteryCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"jjhdLotteryCallback")
                if ret==true then
                    acVo:updateSpecialData(sData.data.jjhd)
                    self.award={}
                    if base.harmonyversion==1 and sData.data.jjhd.hReward then
                        local rd=FormatItem(sData.data.jjhd.hReward[1])[1]
                        table.insert(self.award,rd)
                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                    end
                    for k,v in pairs(sData.data.jjhd.allreward) do
                        local obj=FormatItem(v)[1]
                        table.insert(self.award,obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                    end
                    local function playCallback()
                        local function btnEnableDelay()
                            self.multiCostBtn:setEnabled(true)
                            self.oneCostBtn:setEnabled(true)
                        end
                        local delay=CCDelayTime:create(1.5)
                        local callFunc2=CCCallFuncN:create(btnEnableDelay)
                        local acArr=CCArray:create()
                        acArr:addObject(delay)
                        acArr:addObject(callFunc2)
                        local seq=CCSequence:create(acArr)
                        self.bgLayer:runAction(seq)

                        G_showRewardTip(self.award,true)
                        self:updateUI()
                        self:initShips()
                        self.award={}
                    end

                    playerVoApi:setGems(playerVoApi:getGems()-acVo.cost2)
                    self:playLottery(sData.data.jjhd.spflag,playCallback)
                end
            end
            local free = 0
            if(acJjhdVoApi:isFree()==true)then
                free = 1
            end
            socketHelper:jjhd_lottery(5,free,jjhdLotteryCallback)
        end

        local function buyGems()
            if G_checkClickEnable()==false then
                do
                    return
                end
            end
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end

        local function touchBuy()
            jjhdLottery()
        end

        local acVo=acJjhdVoApi:getAcVo()
        if acJjhdVoApi:isFree()==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jjhd_has_free"),30)
            do return end
        end

        if playerVo.gems<tonumber(acVo.cost2) then
            local num=tonumber(acVo.cost2)-playerVo.gems
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(acVo.cost2),playerVo.gems,num}),nil,self.layerNum+1)
        -- elseif tonumber(acVo.cost2) > 0 then
        --     local smallD=smallDialog:new()
        --     smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("activity_slotMachine_getTip",{tonumber(acVo.cost2)}),nil,self.layerNum+1)
        else--[[if tonumber(acVo.cost2) == 0 then]]
            touchBuy()
        end
    end
    local multiCostBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",multiCost,8,getlocal("ac_jjhd_multi"),22,9)
    multiCostBtn:setAnchorPoint(ccp(0.5,0.5))
    self.multiCostBtn=multiCostBtn
    local multiCostMenu=CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    multiCostMenu:setPosition(ccp(480,G_VisibleSizeHeight-882-yPosOffset))
    self.bgLayer:addChild(multiCostMenu)

    local function clickLogHandler()
        local function getReportLogCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then 
                if sData.data.report ==nil or #sData.data.report ==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                    do return end
                end

                local record={}
                if sData.data.report then
                    for k,v in pairs(sData.data.report) do
                      if v[3] and v[3]==1 then
                        if(base.harmonyversion==1)then
                            desc=getlocal("sh_ac_jjhd_one").."("..getlocal("ac_jjhd_point",{v[5]})..")"
                        else
                            desc=getlocal("ac_jjhd_one").."("..getlocal("ac_jjhd_point",{v[5]})..")"
                        end
                      else
                        if(base.harmonyversion==1)then
                            desc=getlocal("sh_ac_jjhd_multi").."("..getlocal("ac_jjhd_point",{v[5]})..")"
                        else
                            desc=getlocal("ac_jjhd_multi").."("..getlocal("ac_jjhd_point",{v[5]})..")"
                        end
                      end
                      reward={}
                      if v[4] then
                        table.insert(reward,FormatItem(v[4][1])[1])
                    end
                      for m,n in pairs(v[2]) do
                          if n.se then
                            n.se2=n.se
                            n.se=nil
                          end
                          table.insert(reward,FormatItem(n)[1])
                      end
                      local colorTb={nil,G_ColorYellowPro,nil}
                      table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
                    end
                end
                local function sortFunc(a,b)
                    if a and b and a.time and b.time then
                        return tonumber(a.time)>tonumber(b.time)
                    end
                end
                table.sort(record,sortFunc)
                local recordCount=SizeOfTable(record)
                if recordCount==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                    do return end
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
            end
        end
        socketHelper:jjhd_getReportLog(getReportLogCallback)
    end
    local logSp=LuaCCSprite:createWithSpriteFrameName("acCollect_history.png",clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum-1)*20-2)
    logSp:setPosition(495,G_VisibleSizeHeight-695-yPosOffset/2)
    self.bgLayer:addChild(logSp)
    
    local logLb=GetTTFLabel(getlocal("ac_jjhd_log"),22)
    logLb:setAnchorPoint(ccp(0.5,1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb)
    logLb:setPosition(ccp(495,G_VisibleSizeHeight-735-yPosOffset/2))

    self:updateUI()
    self:initShips()

    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acJjhdVoApi.name)
        local reward = FormatItem(rewardData)[1]

        -- local shenHeBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
        -- shenHeBg:setAnchorPoint(ccp(0.5,0.5))
        -- self.bgLayer:addChild(shenHeBg)
        -- shenHeBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-930-yPosOffset))
        -- shenHeBg:setScaleX(300/shenHeBg:getContentSize().width)
        -- shenHeBg:setScaleY(30/shenHeBg:getContentSize().height)

        local shenHeLb=GetTTFLabel(getlocal("sh_ac_jjhd_shenHeDesc",{reward.name}),20)
        shenHeLb:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-785-yPosOffset))
        shenHeLb:setColor(ccc3(112,148,163))

        -- local btnOne = tolua.cast(self.bgLayer:getChildByTag(6),"CCMenuItemSprite")
        local btnLbOne = tolua.cast(self.oneCostBtn:getChildByTag(7),"CCLabelTTF")
        btnLbOne:setString(getlocal("sh_ac_jjhd_one"))

        -- local btnMulti = tolua.cast(self.bgLayer:getChildByTag(8),"CCMenuItemSprite")
        local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9),"CCLabelTTF")
        btnLbMulti:setString(getlocal("sh_ac_jjhd_multi"))
    end
end

function acJjhdTab1:shuffle(t)
    if type(t)~="table" then
        return
    end
    local l=#t
    local tab={}
    local index=1
    while #t~=0 do
        local n=math.random(0,#t)
        if t[n]~=nil then
            tab[index]=t[n]
            table.remove(t,n)
            index=index+1
        end
    end
    return tab
end

function acJjhdTab1:initShips()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end
    local shipBg = self.shipBg
    shipBg:removeAllChildrenWithCleanup(true)
    shipBg:setPosition(ccp(200,G_VisibleSizeHeight-600-yPosOffset/2))

    local ships={10033,10013,10023,10003,10043}
    ships=self:shuffle(ships)
    local flags={1,2,3,4,5}
    flags=self:shuffle(flags)
    local pos={ccp(shipBg:getContentSize().width/2,shipBg:getContentSize().height/2),
               ccp(shipBg:getContentSize().width/2-90,shipBg:getContentSize().height/2+50*2),
               ccp(shipBg:getContentSize().width/2+90,shipBg:getContentSize().height/2+40),
               ccp(shipBg:getContentSize().width/2-90,shipBg:getContentSize().height/2-40),
               ccp(shipBg:getContentSize().width/2+90,shipBg:getContentSize().height/2-50*2)}
    for i=1,5 do
        local pic = tankCfg[ships[i]].iconBig
        local shipSp=CCSprite:createWithSpriteFrameName(pic)
        shipSp:setPosition(pos[i])
        shipSp:setScale(0.4)
        shipSp:setFlipX(true)
        shipBg:addChild(shipSp,1)
        shipSp:setTag(1000+i)

        local flag=CCSprite:createWithSpriteFrameName("acJjhd_flag"..flags[i]..".png")
        flag:setPosition(pos[i])
        -- flag:setScale(0.4)
        -- flag:setFlipX(true)
        shipBg:addChild(flag,1)
        -- flag:setTag(1000+i)
        flag:setPositionY(flag:getPositionY()+15)
        flag:setPositionX(flag:getPositionX()+30)
    end

    targetBg=self.targetBg
    targetBg:removeAllChildrenWithCleanup(true)

    local acVo=acJjhdVoApi:getAcVo()
    local pic = tankCfg[ships[acVo.sp]].iconBig
    local specialShipSp=CCSprite:createWithSpriteFrameName(pic)
    specialShipSp:setPosition(targetBg:getContentSize().width/2,targetBg:getContentSize().height/2)
    specialShipSp:setScale(0.4)
    specialShipSp:setFlipX(true)
    targetBg:addChild(specialShipSp,1)

    local specialFlag=CCSprite:createWithSpriteFrameName("acJjhd_flag"..flags[acVo.sp]..".png")
    specialFlag:setPosition(targetBg:getContentSize().width/2+30,targetBg:getContentSize().height/2+15)
    -- specialFlag:setScale(0.4)
    -- specialFlag:setFlipX(true)
    targetBg:addChild(specialFlag,1)
end

function acJjhdTab1:playLottery(data,callback)
    self.multiCostBtn:setEnabled(false)
    self.oneCostBtn:setEnabled(false)
    local shipBg = self.shipBg
    local pos={{shipBg:getPositionX(),shipBg:getPositionY()},
               {shipBg:getPositionX()+90,shipBg:getPositionY()-50*2},
               {shipBg:getPositionX()-90,shipBg:getPositionY()-40},
               {shipBg:getPositionX()+90,shipBg:getPositionY()+40},
               {shipBg:getPositionX()-90,shipBg:getPositionY()+50*2}}

    if(#data==1)then
        local function boom()
            local curShip = tolua.cast(shipBg:getChildByTag(1000+data[1]),"CCSprite")
            if(curShip==nil)then
                do return end
            end

            local boomFrameName="newDestory1_1.png" --爆炸
            local boomSp=CCSprite:createWithSpriteFrameName(boomFrameName)
            boomSp:setAnchorPoint(ccp(0.5,0.5))
            boomSp:setPosition(curShip:getPositionX(),curShip:getPositionY()+20)
            shipBg:addChild(boomSp,3)

            local  boomArr=CCArray:create()
            for kk=1,22 do
                local nameStr="newDestory1_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                boomArr:addObject(frame)
            end
            local animation=CCAnimation:createWithSpriteFrames(boomArr)
            animation:setDelayPerUnit(0.04)
            local animate1=CCAnimate:create(animation)
            boomSp:runAction(animate1)
                
            local x,y=curShip:getPositionX(),curShip:getPositionY()+75
            local function runDie()
                local mzFrameName="newDie_1.png" --命中动画
                local mzSp=CCSprite:createWithSpriteFrameName(mzFrameName)
                mzSp:setAnchorPoint(ccp(0.5,0.5))
                mzSp:setPosition(x,y)
                shipBg:addChild(mzSp,2)
              
                local  mzArr=CCArray:create()
                for kk=1,14 do
                    local nameStr="newDie_"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    mzArr:addObject(frame)
                end
                local animation=CCAnimation:createWithSpriteFrames(mzArr)
                animation:setDelayPerUnit(0.08)
                local animate2=CCAnimate:create(animation)
                local repeatForever=CCRepeatForever:create(animate2)
                mzSp:runAction(repeatForever)
            end
            local acArr=CCArray:create()
            local delay=CCDelayTime:create(0.04*10)
            acArr:addObject(delay)
            local callFunc1=CCCallFuncN:create(runDie)
            acArr:addObject(callFunc1)
            local seq=CCSequence:create(acArr)
            shipBg:runAction(seq)
        end

        local queue={2,4,5,3,1}
        local acArr=CCArray:create()
        for i=1,5 do
            local move=CCMoveTo:create(0.3,ccp(pos[queue[i]][1],pos[queue[i]][2]))
            acArr:addObject(move)
        end
        local move=CCMoveTo:create(0.5,ccp(pos[data[1]][1],pos[data[1]][2]))
        acArr:addObject(move)
        local delay=CCDelayTime:create(0.3)
        acArr:addObject(delay)
        local move=CCMoveBy:create(0.05,ccp(-20,0))
        acArr:addObject(move)
        local move=CCMoveBy:create(0.05,ccp(20,0))
        acArr:addObject(move)
        local callFunc1=CCCallFuncN:create(boom)
        acArr:addObject(callFunc1)
        local delay=CCDelayTime:create(0.3*5+0.5+0.4)
        acArr:addObject(delay)
        local callFunc2=CCCallFuncN:create(callback)
        acArr:addObject(callFunc2)
        local seq=CCSequence:create(acArr)
        shipBg:runAction(seq)
    else
        local moveTime = 0.5
        local function boom()
            for i=1,5 do
                local function createBoom()
                    local curShip = tolua.cast(shipBg:getChildByTag(1000+i),"CCSprite")
                    if(curShip==nil)then
                        do return end
                    end

                    local boomFrameName="newDestory1_1.png" --爆炸
                    local boomSp=CCSprite:createWithSpriteFrameName(boomFrameName)
                    boomSp:setAnchorPoint(ccp(0.5,0.5))
                    boomSp:setPosition(curShip:getPositionX(),curShip:getPositionY()+20)
                    shipBg:addChild(boomSp,3)

                    local  boomArr=CCArray:create()
                    for kk=1,22 do
                        local nameStr="newDestory1_"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        boomArr:addObject(frame)
                    end
                    local animation=CCAnimation:createWithSpriteFrames(boomArr)
                    animation:setDelayPerUnit(0.04)
                    local animate1=CCAnimate:create(animation)
                    boomSp:runAction(animate1)

                    local function runDie()
                        local mzFrameName="newDie_1.png" --命中动画
                        local mzSp=CCSprite:createWithSpriteFrameName(mzFrameName)
                        mzSp:setAnchorPoint(ccp(0.5,0.5))
                        mzSp:setPosition(curShip:getPositionX(),curShip:getPositionY()+75)
                        shipBg:addChild(mzSp,2)
                      
                        local  mzArr=CCArray:create()
                        for kk=1,14 do
                            local nameStr="newDie_"..kk..".png"
                            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                            mzArr:addObject(frame)
                        end
                        local animation=CCAnimation:createWithSpriteFrames(mzArr)
                        animation:setDelayPerUnit(0.08)
                        local animate2=CCAnimate:create(animation)
                        local repeatForever=CCRepeatForever:create(animate2)
                        mzSp:runAction(repeatForever)
                    end
                    local acArr=CCArray:create()
                    local delay=CCDelayTime:create(0.04*10)
                    acArr:addObject(delay)
                    local callFunc1=CCCallFuncN:create(runDie)
                    acArr:addObject(callFunc1)
                    local seq=CCSequence:create(acArr)
                    shipBg:runAction(seq)
                end

                local acArr=CCArray:create()
                local delay=CCDelayTime:create((moveTime+0.4)*i)
                local callFunc=CCCallFuncN:create(createBoom)
                acArr:addObject(delay)
                acArr:addObject(callFunc)
                local seq=CCSequence:create(acArr)
                shipBg:runAction(seq)
            end
        end

        local acArr=CCArray:create()
        local callFunc1=CCCallFuncN:create(boom)
        local callFunc2=CCCallFuncN:create(callback)
        for i=2,5 do
            local idx = math.random(2,5)
            local move=CCMoveTo:create(0.3,ccp(pos[idx][1],pos[idx][2]))
            acArr:addObject(move)
        end
        acArr:addObject(callFunc1)
        for i=1,5 do
            local move=CCMoveTo:create(moveTime,ccp(pos[i][1],pos[i][2]))
            acArr:addObject(move)
            local delay=CCDelayTime:create(0.3)
            acArr:addObject(delay)
            local move=CCMoveBy:create(0.05,ccp(-20,0))
            acArr:addObject(move)
            local move=CCMoveBy:create(0.05,ccp(20,0))
            acArr:addObject(move)
        end
        local move=CCMoveTo:create(1,ccp(pos[2][1],pos[2][2]))
        acArr:addObject(move)
        local delay=CCDelayTime:create(2)
        acArr:addObject(delay)
        acArr:addObject(callFunc2)
        local seq=CCSequence:create(acArr)
        shipBg:runAction(seq)
    end
end

function acJjhdTab1:updateUI()
    local acVo=acJjhdVoApi:getAcVo()

    -- self.timesLabel:setString(getlocal("ac_jjhd_times",{acVo.goldballs}))
    self.pointLabel:setString(getlocal("ac_jjhd_point",{acVo.s}))
    if(acJjhdVoApi:isFree()==true)then
        self.oneCostLb:setString(getlocal("daily_lotto_tip_2"))
    else
        self.oneCostLb:setString(tostring(acVo.cost1))
    end
end

function acJjhdTab1:daDian(type,num)
    local events={}
    local oneKey="ac_jjhd_"..type
    events[oneKey]={type=2,value=num}
    G_dadian(events)
end

function acJjhdTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
        self.award={}
    end
end