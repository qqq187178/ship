acZyscDialog = commonDialog:new()

function acZyscDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    self.rd={}
    
    require "luascript/script/config/gameconfig/zyscCfg"
    local vo=acZyscVoApi:getAcVo()
    local cfg=zyscCfg["cfg"..vo.version]
    vo:updateSpecialData(cfg)
    return nc;
end

function acZyscDialog:initTableView()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.zysc then
            acZyscVoApi:updata(sData.data.zysc)
            self:initShenHe()
            self:initxx()
        end
    end
    socketHelper:zysc_refresh(realSwitchSubTab)
end

function acZyscDialog:initxx()
    self.panelLineBg:setVisible(false)
    local acVo = acZyscVoApi:getAcVo()
    
    local bkgW=640
    local bkgH=154
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local backSprite=CCSprite:create("public/acZyscTitleBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 85)
    self.bgLayer:addChild(backSprite)
    
    local acVo = acZyscVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local messageLabel = GetTTFLabel(timeStr, G_t21)
    messageLabel:setAnchorPoint(ccp(0.5, 1))
    messageLabel:setPosition(bkgW*0.5,bkgH-2)
    backSprite:addChild(messageLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(450, 80), getlocal("ac_zysc_desc"), G_t5, kCCTextAlignmentLeft)
    backSprite:addChild(desTv)
    desTv:setPosition(110,28)
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setFontSize(20)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={self.tabStr,"\n",getlocal("ac_zysc_info3"),"\n",getlocal("ac_zysc_info2"),"\n",getlocal("ac_zysc_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(bkgW - 45, bkgH - 30))
    backSprite:addChild(menuDesc,1) 
    -------------------------------------------------------------------

    self.tvH=G_VisibleSizeHeight-260
    self.sidx=1
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, self.tvH), nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(10, 20))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    local function tmpFunc()
        self:stopEff()
    end
    local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
    maskSp:setOpacity(0)
    maskSp:setTouchPriority(-(self.layerNum-1)*20-50)
    maskSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    maskSp:setPosition(9999,0)
    self.bgLayer:addChild(maskSp,50)
    self.maskSp=maskSp
    
    self:updateUI()
end

function acZyscDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return 1
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth, self.tvH)
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local vo=acZyscVoApi:getAcVo()

        local function clkFun(a,b,tag)
            self.sidx=tag
            self:updateUI()
        end

        local tabW=158
        local tabH=177
        local sy=self.tvH-tabH
        local bkgTb={"medal_icon_quality3.png","medal_icon_quality4.png","medal_icon_quality5.png"}
        for i=1,4 do
            local tabBkg = LuaCCSprite:createWithSpriteFrameName(self.sidx==i and "ac_zysc_tab2.png" or "ac_zysc_tab1.png",function()end)
            tabBkg:setContentSize(CCSizeMake(tabW, tabH))
            tabBkg:setAnchorPoint(ccp(1, 0))
            tabBkg:setPosition(tabW*i-5, sy)
            cell:addChild(tabBkg,2)

            local btnLb=GetTTFLabelWrap(getlocal("ac_zysc_btnLb"..vo.titles[i]),G_getLS(22,18),CCSizeMake(135,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            btnLb:setAnchorPoint(ccp(0.5,0.5))
            btnLb:setPosition(tabW*0.5,tabH-30)
            btnLb:setColor(G_ColorYellowPro)
            tabBkg:addChild(btnLb)

            local btnBkg = LuaCCSprite:createWithSpriteFrameName(bkgTb[vo.style[i]],clkFun);
            btnBkg:setAnchorPoint(ccp(0.5,0));
            btnBkg:setTouchPriority(-(self.layerNum)*20-2)
            btnBkg:setPosition(tabW*0.5,30)
            btnBkg:setScale(0.8)
            btnBkg:setTag(i)
            tabBkg:addChild(btnBkg)

            local btnSp = LuaCCSprite:createWithSpriteFrameName(vo.pics[i],clkFun);
            btnSp:setAnchorPoint(ccp(0.5,0.5));
            btnSp:setPosition(btnBkg:getContentSize().width*0.5,btnBkg:getContentSize().height*0.5)
            btnBkg:addChild(btnSp)
        end

        -----------------------------------

        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
        local bkg2=CCSprite:create("public/ac_zysc_bkg.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        bkg2:setAnchorPoint(ccp(0,1))
        bkg2:setPosition(0, sy)
        cell:addChild(bkg2)
        self.bkg2=bkg2

        local boxSp = LuaCCSprite:createWithSpriteFrameName("ac_zysc_box"..vo.style[self.sidx]..".png", function()end)
        boxSp:setAnchorPoint(ccp(0.5, 0.5))
        boxSp:setPosition(320, 191.5)
        bkg2:addChild(boxSp)
        -----------------------------------

        local curNum=vo.times[self.sidx]
        local maxNum=vo.needNum[self.sidx]
        local descLb3=GetTTFLabelWrap(getlocal("ac_zysc_lb4",{curNum%maxNum,maxNum}),22,CCSizeMake(500,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb3:setAnchorPoint(ccp(0,0.5))
        descLb3:setPosition(20,sy-35)
        descLb3:setColor(ccc3(243,209,92))
        cell:addChild(descLb3)

        local titleStr=getlocal("ac_zysc_btnLb"..self.sidx)
        local hasNum=math.floor(curNum/maxNum)
        local drawEdNum=vo.box[self.sidx]
        local canNum=hasNum-drawEdNum

        local function showRewardFun()
            if canNum>0 then
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.zysc then
                        acZyscVoApi:updata(sData.data.zysc)
                        FormatItem2(sData.data.zysc.r,true,true)
                        self:updateUI()
                        G_dadian2("ac_zysc_draw_"..self.sidx,canNum)
                    end
                end
                socketHelper:zysc_reward(self.sidx,canNum,realSwitchSubTab)
            else
                local award=vo.stepGift[self.sidx].r
                local titleStr=getlocal("ac_zysc_lb2",{titleStr})
                G_showReward2(award,self.layerNum+1,CCSizeMake(600,650),true,titleStr)
            end
        end
        local rdBtn = LuaCCSprite:createWithSpriteFrameName("ac_zysc_rdBtn.png", showRewardFun)
        rdBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        rdBtn:setAnchorPoint(ccp(0.5, 0))
        rdBtn:setPosition(G_VisibleSizeWidth-50, descLb3:getPositionY()-50)
        cell:addChild(rdBtn)

        local labX = GetTTFLabel("x"..canNum,25)
        labX:setAnchorPoint(ccp(0.5, 0.5))
        labX:setPosition(rdBtn:getPositionX(), rdBtn:getPositionY())
        cell:addChild(labX,2)

        -----------------------------------------------
        local logSy=200
        local function clickBoxHandler()
            local award=vo["pool"..self.sidx]
            local titleStr=getlocal("ac_zysc_lb1",{titleStr})
            G_showReward2(award,self.layerNum+1,CCSizeMake(600,650),true,titleStr)
        end
        local adBtn = LuaCCSprite:createWithSpriteFrameName("ac_common_reward.png", clickBoxHandler)
        adBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        adBtn:setAnchorPoint(ccp(0.5, 0))
        adBtn:setPosition(60, logSy)
        cell:addChild(adBtn)
        adBtn:setScale(0.6)
        
        local awardLb = GetTTFLabelWrap(getlocal("activity_bzdh_award"), 20, CCSizeMake(100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
        awardLb:setAnchorPoint(ccp(0.5, 1))
        cell:addChild(awardLb, 1)
        awardLb:setPosition(ccp(60, logSy))


        -- 添加抽奖记录
        local function clickLogHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:recordHandler()
        end
        local logSp = LuaCCSprite:createWithSpriteFrameName("ac_common_log.png", clickLogHandler)
        logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        logSp:setScale(0.6)
        logSp:setAnchorPoint(ccp(0.5, 0))
        logSp:setPosition(G_VisibleSizeWidth - 60,logSy)
        cell:addChild(logSp, 1)
        
        local logLb = GetTTFLabel(getlocal("activity_bzdh_log"), 20)
        logLb:setAnchorPoint(ccp(0.5, 1))
        cell:addChild(logLb, 1)
        logLb:setPosition(ccp(G_VisibleSizeWidth - 60, logSy))

        -----------------------------------------------
        local function btnCallback(tag,object)
            local costNum=vo["cost"..tag][self.sidx]
            local freeNum=acZyscVoApi:isFree()==true and 1 or 0

            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.zysc then
                    acZyscVoApi:updata(sData.data.zysc)
                    self.rd=G_clone(sData.data.zysc.r)
                    if base.harmonyversion==1  and sData.data.zysc.hReward then
                        self.rd["p"]=sData.data.zysc.hReward.p
                    end
                    print("ss..s..s.s.s.s..")
                    G_dayin(self.rd)
                    self:playEff()
                    G_dadian2("ac_zysc_buy_"..self.sidx.."_"..tag,1)
                    if freeNum==1 then
                    else
                        playerVoApi:setValue("gems",playerVoApi:getGems()-costNum)
                    end
                end
            end

            if acZyscVoApi:isFree()==true and self.sidx~=1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zysc_lb3"),30)
                return
            end

            local function callFun()
                socketHelper:zysc_lottery(freeNum,tag==2 and 10 or 1,self.sidx,realSwitchSubTab)
            end

            if freeNum==1 then
                callFun()
            else
                G_checkGem(costNum, getlocal("ac_jhxg_lb4", {costNum}), self.layerNum, callFun)
            end
        end

        local leftPosX=G_VisibleSizeWidth*0.5-150
        local rightPosX=G_VisibleSizeWidth*0.5+150

        local lbY=90
        local goldSp1=CCSprite:createWithSpriteFrameName("IconGold.png")
        goldSp1:setAnchorPoint(ccp(1,0.5))
        goldSp1:setPosition(ccp(leftPosX-10,lbY))
        cell:addChild(goldSp1)
        goldSp1:setScale(1.5)

        local gemsLabel1=GetTTFLabel(vo.cost1[self.sidx],25)
        gemsLabel1:setAnchorPoint(ccp(0,0.5))
        gemsLabel1:setPosition(ccp(leftPosX,lbY))
        cell:addChild(gemsLabel1,1)

        local goldSp2=CCSprite:createWithSpriteFrameName("IconGold.png")
        goldSp2:setAnchorPoint(ccp(1,0.5))
        goldSp2:setPosition(ccp(rightPosX-10,lbY))
        cell:addChild(goldSp2)
        goldSp2:setScale(1.5)

        local gemsLabel2=GetTTFLabel(vo.cost2[self.sidx],25)
        gemsLabel2:setAnchorPoint(ccp(0,0.5))
        gemsLabel2:setPosition(ccp(rightPosX,lbY))
        cell:addChild(gemsLabel2,1)

        local oneBtnStr=getlocal("ac_zysc_btnLb",{1})
        local isEnable=true
        local isEnable2=true
        if acZyscVoApi:isFree()==true then
            if self.sidx==1 then
                goldSp1:setVisible(false)
                gemsLabel1:setVisible(false)
                oneBtnStr=getlocal("daily_lotto_tip_2")
                isEnable2=false
            else
                isEnable=false
                isEnable2=false
            end
        end
        
        local BtnStrSize = G_getLS(25,20)
        local btnY=35
        local lotteryOneBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",btnCallback,1,oneBtnStr,BtnStrSize)
        lotteryOneBtn:setAnchorPoint(ccp(0.5,0.5))
        local lotteryMenu=CCMenu:createWithItem(lotteryOneBtn)
        lotteryMenu:setPosition(ccp(leftPosX,btnY))
        lotteryMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(lotteryMenu,2)
        lotteryOneBtn:setEnabled(isEnable)

        local lotteryTenBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",btnCallback,2,getlocal("ac_zysc_btnLb",{10}),BtnStrSize)
        lotteryTenBtn:setAnchorPoint(ccp(0.5,0.5))
        local lotteryMenu1=CCMenu:createWithItem(lotteryTenBtn)
        lotteryMenu1:setPosition(ccp(rightPosX,btnY))
        lotteryMenu1:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(lotteryMenu1,2)
        lotteryTenBtn:setEnabled(isEnable2)

        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acZyscDialog:playEff()
    self.maskSp:setPosition(0,0)

    local function onScaleShow()
        self:stopEff()
    end

    if self.diceSp==nil then
        self.diceSp=CCSprite:createWithSpriteFrameName("ac_zysc_eff0.png")
        self.diceSp:setAnchorPoint(ccp(0.5,0.5))
        self.diceSp:setPosition(323, 190)
        self.diceSp:setScale(2)
        self.bkg2:addChild(self.diceSp)
    end

    local pzArr1=CCArray:create()
    for kk=1,13 do
        local nameStr="ac_zysc_eff"..(kk-1)..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr1:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(pzArr1)
    animation:setDelayPerUnit(0.08)

    local aniArr=CCArray:create()
    local animate=CCAnimate:create(animation)
    local callFunc=CCCallFunc:create(onScaleShow)
    aniArr:addObject(animate)
    aniArr:addObject(callFunc)
    local seq=CCSequence:create(aniArr)
    self.diceSp:runAction(seq)
end

function acZyscDialog:stopEff()
    self.maskSp:setPosition(9999,0)
    FormatItem2(self.rd,true,true)
    self:updateUI()

    self.diceSp:stopAllActions()
    self.diceSp:removeFromParentAndCleanup(true)
    self.diceSp=nil
end

function acZyscDialog:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.report and #sData.data.report==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local record={}
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                  local desc=getlocal("ac_zysc_btnLb",{v[2]})
                  reward={}
                  if v[4] then
                    table.insert(reward,FormatItem(v[4][1])[1])
                  end
                  for m,n in pairs(v[3]) do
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
    socketHelper:zysc_getReportLog(self.sidx, callback)
end

function acZyscDialog:updateUI()
    if self.tv then
        self.tv:reloadData()
    end
end

function acZyscDialog:initShenHe()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward("zysc")
        local reward = FormatItem(rewardData)[1]
        local shenheLb=getlocal("sh_ac_hljf_shenHeDesc",{reward.name})

        local shenHedescLb=GetTTFLabel(shenheLb,22)
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,135))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb,10)
        self.tabStr = getlocal("sh_ac_hljf_info5",{reward.name})
    else
        self.tabStr = ""
    end
end

function acZyscDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

