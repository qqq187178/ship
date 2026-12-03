acJrhdTab1 ={}
function acJrhdTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acJrhdTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local function touchLuaSpr()
        self:stopEff()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-10)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg

    self:initTableView()
    return self.bgLayer
end

function acJrhdTab1:initTableView()
    -- 背景
    G_addSp_noPlist(self.bgLayer, "public/ac_jrhd_bkg.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(G_SW/2,0),{anchorCcp=ccp(0.5,0), childNum=1})

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, G_SH-193), 4, "ac_jrhd_tab1_info", {childNum=12, anchorCcp=ccp(1, 0.5)})

    self:initTitle()
end

function acJrhdTab1:initTitle()
    -- 奖励预览
    local function showRFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        acJrhdVoApi:showRewardDialog({layerNum = self.layerNum + 1})
    end
    local btnPreview,menuPreview = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-40, G_SH-290), nil, "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", showRFunc, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=7})

    -- 抽奖记录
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
    local logSp = LuaCCSprite:createWithSpriteFrameName("adj_icon_record.png", clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    logSp:setAnchorPoint(ccp(0.5, 0.5))
    logSp:setPosition(menuPreview:getPositionX(), G_SH-815)
    self.bgLayer:addChild(logSp, 2)

    self.tvH=G_VisibleSizeHeight-170
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,self.tvH),nil)
    -- tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0, 0))
    -- tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv, 2)
    self.tv=tv

    self:updateUI()
end

function acJrhdTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acJrhdVoApi:getAcVo()
    local addy=G_is5x(0,-55)
    local btnY=95
    local beginX=(G_SW-366)/2+60

    ---------------
    -- 积分值
    local scoreBg = G_addSp(cell,ccp(G_SW/2,self.tvH-65),"newUI_bkg25.png",{anchorCcp=ccp(0.5,1), childNum=1})
    local jfLb = GetTTFLabelWrap(getlocal("ac_jrhd_lb8",{vo.pscore}), G_getLS(22,16), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    jfLb:setAnchorPoint(ccp(0.5, 0.5))
    jfLb:setPosition(getCenterPoint(scoreBg))
    scoreBg:addChild(jfLb)

    --------------- 
    -- 进度条背景
    local barBg = G_addSp(cell, ccp(0, self.tvH-643), "ac_jrhd_proContainer.png", {anchorCcp=ccp(0,0.5), childNum=1})

    local colorNeedCfg = vo.acCfg.colorNeed
    local lbColorTb = {ccc3(219, 219, 219), ccc3(101, 204, 255), ccc3(255, 225, 108)}
    local rtTb2={jrhd={{jrhd_a1=vo.jrhd_a1, index=1},{jrhd_a2=vo.jrhd_a2, index=2},{jrhd_a3=vo.jrhd_a3, index=3}}}
    local rtTb=FormatItem(rtTb2,true,true)
    for ii=1,3 do
        local function showTip()
            propInfoDialog:create(sceneGame,rtTb[ii],self.layerNum+1,nil,nil,"")
        end
        local icon=LuaCCSprite:createWithSpriteFrameName(rtTb[ii].pic,showTip)
        icon:setAnchorPoint(ccp(0.5,0))
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setPosition(beginX+(ii-1)*122, btnY+45)
        cell:addChild(icon)

        -- 数量
        local numBg = G_addSp(cell, ccp(icon:getPositionX(), icon:getPositionY()-6), "ac_jrhd_numBg.png", {anchorCcp=ccp(0.5,0), childNum=1})
        local numLb=GetTTFLabel("x"..FormatNumber(rtTb[ii].num),20)
        numLb:setAnchorPoint(ccp(0.5,0.5))
        numLb:setPosition(getCenterPoint(numBg))
        numBg:addChild(numLb, 2)

        -- 进度条
        local per = vo.flowers[ii]/colorNeedCfg[ii] * 100

        local proBar = AddProgramTimer(barBg,ccp(118, G_getH(barBg)-30-(ii-1)*24),ii,21,nil,"ac_jrhd_proBkg.png", "ac_jrhd_pro"..ii..".png",13,1,1)
        local timerSpriteLv = barBg:getChildByTag(ii)
        timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
        local minPercentage = math.min(per,100)
        timerSpriteLv:setPercentage(minPercentage)

        local proLb = G_addLb(barBg, ccp(223, G_getH(barBg)-30-(ii-1)*24), getlocal("ac_ghost_lb3", {per}), 20, {anchorCcp=ccp(0,0.5),fColor=lbColorTb[ii]})
    end

    -- 按钮
    local function onClick(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jrhd and self and self.bgLayer then
                self:dadian(4)
                acJrhdVoApi:updata(sData.data.jrhd)
                self.rewardTb=sData.data.jrhd.reward
                self:playEff(cell)
            end
        end
        socketHelper:jrhd_sflowers(realSwitchSubTab)
    end

    local buyItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",onClick,1,getlocal("ac_jrhd_lb5"),25)
    buyItem:setAnchorPoint(ccp(0.5,0.5))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(G_VisibleSizeWidth*0.5, btnY)
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    cell:addChild(buyBtn)

    if vo.jrhd_a1>0 or vo.jrhd_a2>0 or vo.jrhd_a3>0 then
        buyItem:setEnabled(true)
    else
        buyItem:setEnabled(false)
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

function acJrhdTab1:stopEff()
    self:showReward()
    if self.bigEff then
        self.bigEff:stopAllActions()
        self.bigEff:removeFromParentAndCleanup(true)
        self.bigEff=nil
    end
    self:updateUI()
    if self.touchDialogBg then
        self.touchDialogBg:setPosition(ccp(9999,0))
    end
end

function acJrhdTab1:playEff(cell)
    self.touchDialogBg:setPosition(ccp(0,0))

    local function callFun()
        self:stopEff()
    end
    local effSp = G_addOneEff(cell, ccp(G_SW/2, self.tvH/2), 9, "ac_jrhd_lightEff", {delay = 0.1, isOne=true, callBack=callFun, startIdx=0, childNum=20, scale=2, anchorCcp=ccp(0.5,0.5)})
    G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)

    do return end

    self.bigEff=CCSprite:createWithSpriteFrameName("ac_jrhd_eff1.png")
    self.bigEff:setAnchorPoint(ccp(0.5,0.5))
    self.bigEff:setScale(2)
    self.bigEff:setPosition(400,400)
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_ONE
    blendFunc.dst = GL_ONE
    self.bigEff:setBlendFunc(blendFunc)
    cell:addChild(self.bigEff,20)

    local effTb={1,2,3,3,2,1,1,2,3}
    local pzArr1=CCArray:create()
    for kk=1,9 do
        local nameStr="ac_jrhd_eff"..effTb[kk]..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        if frame then
            pzArr1:addObject(frame)
        end
    end
    local animation=CCAnimation:createWithSpriteFrames(pzArr1)
    animation:setDelayPerUnit(0.1)
    local animate=CCAnimate:create(animation)
    self.bigEff:runAction(animate)

    local acArr = CCArray:create()
    local callBackFun1 = CCCallFunc:create(callFun)
    local delayTime1 = CCDelayTime:create(0.1*9)
    acArr:addObject(delayTime1)
    acArr:addObject(callBackFun1)
    local seq = CCSequence:create(acArr)
    self.bigEff:runAction(seq)
end

function acJrhdTab1:showReward()
    local rdTb=self.rewardTb
    if rdTb and #rdTb==0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jrhd_lb13"),30)
        do return end
    end

    local record={}
    if rdTb then
        for k,v in pairs(rdTb) do
          FormatItem2(v[2],true,false)

          local nameStr=""
          if v[1]=="jrhd_a4" or v[1]=="jrhd_a1" then
            nameStr=getlocal("ac_jrhd_item_flower1")
          elseif v[1]=="jrhd_a5" or v[1]=="jrhd_a2" then
            nameStr=getlocal("ac_jrhd_item_flower2")
          else
            nameStr=getlocal("ac_jrhd_item_flower3")
          end
          desc=getlocal("ac_jrhd_lb7",{nameStr})
          reward={}
          for m,n in pairs(v[2]) do
              if n.se then
                n.se2=n.se
                n.se=nil
              end
              table.insert(reward,FormatItem(n)[1])
          end
          local colorTb={nil,G_ColorYellowPro,nil}
          table.insert(record,{award=reward,desc=desc,colorTb=colorTb})
        end
    end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
    acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("ac_jjhd_award"),record,false,self.layerNum+1,function()end,true,0)
end

function acJrhdTab1:recordHandler()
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
                  local nameStr=""
                  if v[1]=="jrhd_a4" or v[1]=="jrhd_a1" then
                    nameStr=getlocal("ac_jrhd_item_flower1")
                  elseif v[1]=="jrhd_a5" or v[1]=="jrhd_a2" then
                    nameStr=getlocal("ac_jrhd_item_flower2")
                  else
                    nameStr=getlocal("ac_jrhd_item_flower3")
                  end
                  desc=getlocal("ac_jrhd_lb7",{nameStr})
                  reward={}
                  for m,n in pairs(v[2]) do
                      if n.se then
                        n.se2=n.se
                        n.se=nil
                      end
                      table.insert(reward,FormatItem(n)[1])
                  end
                  local colorTb={nil,G_ColorYellowPro,nil}
                  table.insert(record,{award=reward,time=v[3],desc=desc,colorTb=colorTb})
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
    socketHelper:jrhd_getReportLog(callback)
end

function acJrhdTab1:dadian(type)
    local events={}
    local oneKey="ac_jrhd_"..type
    events[oneKey]={type=2,value=1}
    G_dadian(events)
end

function acJrhdTab1:updateUI()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acJrhdTab1:dispose()
    G_rj("public/ac_jrhd_bkg.jpg")
    G_rj("public/ac_newBkg.jpg")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
        self=nil
    end
end
