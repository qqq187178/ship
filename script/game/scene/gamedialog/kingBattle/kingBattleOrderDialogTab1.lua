-- 王者之争 王者之证（战令）第一页 战令奖励
kingBattleOrderDialogTab1=commonDialog:new()

function kingBattleOrderDialogTab1:new(topSp)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.topSp = topSp
    self.fenLanIndex = nil
    G_ap("boatImage/newUI2/newUI_iconFlicker")
    return nc
end

function kingBattleOrderDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function kingBattleOrderDialogTab1:initTableView()
    -- G_addSp(self.bgLayer,ccp(G_SW/2,0),"acSjbzl_bottom.png",{anchorCcp=ccp(0.5,0),childNum=0})
    local vo=kingBattleVoApi:getAcVo()
    local cfg=vo.acCfg

    self.fenLanBar = CCSprite:createWithSpriteFrameName("ac_ryml_fenLan_bg.jpg")
    self.fenLanBar:setAnchorPoint(ccp(0.5,0))
    self.fenLanBar:setPosition(G_VisibleSizeWidth* 0.5,100)
    self.bgLayer:addChild(self.fenLanBar)

    self.sx1=5
    self.sx2=142
    self.sx3=390
    self.len=#cfg.gradeList
    self.tvH=110
    self.tvHh2=self.topSp:getPositionY()-self.topSp:getContentSize().height-self.fenLanBar:getPositionY()-self.fenLanBar:getContentSize().height - 50

    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,self.tvHh2),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,self.fenLanBar:getPositionY()+self.fenLanBar:getContentSize().height))
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv)
    self.tv=tv

    local recordPoint = self.tv:getRecordPoint()
    local curL=kingBattleVoApi:getLevel()<1 and 1 or kingBattleVoApi:getLevel()
    recordPoint.y=-self.tvH*(self.len-curL)+self.tvHh2-self.tvH
    self.tv:recoverToRecordPoint(recordPoint)

    self:updateFenLan()

    local topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    topforbidSp:setTouchPriority(-(self.layerNum-1)*20-4)
    topforbidSp:setAnchorPoint(ccp(0,0))
    topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,120))
    topforbidSp:setPosition(0,0)
    topforbidSp:setOpacity(0)
    self.bgLayer:addChild(topforbidSp,2)

    local lbBkg1=LuaCCScale9Sprite:createWithSpriteFrameName("kingBattle_order_lv.png",CCRect(4, 1, 1, 1),function()end)
    lbBkg1:setAnchorPoint(ccp(0,1))
    lbBkg1:setContentSize(CCSize(131,45))
    lbBkg1:setPosition(self.sx1,self.topSp:getPositionY() - self.topSp:getContentSize().height-2)
    self.bgLayer:addChild(lbBkg1)

    local lb1=GetTTFLabelWrap(getlocal("ac_ryml_lb4"),G_getLS(22,18),CCSizeMake(lbBkg1:getContentSize().width-6,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lb1:setAnchorPoint(ccp(0.5, 0.5))
    lb1:setPosition(lbBkg1:getContentSize().width*0.5,lbBkg1:getContentSize().height*0.5)
    lbBkg1:addChild(lb1)

    local lbBkg2=LuaCCScale9Sprite:createWithSpriteFrameName("acSjbzl_jpjl.png",CCRect(8, 1, 1, 1),function()end)
    lbBkg2:setAnchorPoint(ccp(0,1))
    lbBkg2:setContentSize(CCSize(243,45))
    lbBkg2:setPosition(self.sx2,lbBkg1:getPositionY())
    self.bgLayer:addChild(lbBkg2)

    local lb2=GetTTFLabelWrap(getlocal("ac_ryml_lb5"),G_getLS(22,18),CCSizeMake(lbBkg2:getContentSize().width-6,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lb2:setAnchorPoint(ccp(0.5, 0.5))
    -- lb2:setColor(ccc3(47,47,47))
    lb2:setPosition(lbBkg2:getContentSize().width*0.5,lbBkg2:getContentSize().height*0.5)
    lbBkg2:addChild(lb2)

    local lbBkg3=LuaCCScale9Sprite:createWithSpriteFrameName("acSjbzl_ryjl.png",CCRect(8, 1, 1, 1),function()end)
    lbBkg3:setAnchorPoint(ccp(0,1))
    lbBkg3:setContentSize(CCSize(243,45))
    lbBkg3:setPosition(self.sx3,lbBkg1:getPositionY())
    self.bgLayer:addChild(lbBkg3)

    -- local huawenLeft = CCSprite:createWithSpriteFrameName("ac_ryml_huawen.png")
    -- huawenLeft:setAnchorPoint(ccp(0,0.5))
    -- huawenLeft:setPosition(10,lbBkg3:getContentSize().height*0.5)
    -- lbBkg3:addChild(huawenLeft)

    -- local huawenRight = CCSprite:createWithSpriteFrameName("ac_ryml_huawen.png")
    -- huawenRight:setAnchorPoint(ccp(1,0.5))
    -- huawenRight:setPosition(lbBkg3:getContentSize().width-10,lbBkg3:getContentSize().height*0.5)
    -- lbBkg3:addChild(huawenRight)
    -- huawenRight:setFlipX(true)

    local lb3=GetTTFLabelWrap(getlocal("ac_ryml_lb6"),G_getLS(22,18),CCSizeMake(lbBkg3:getContentSize().width-6,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lb3:setAnchorPoint(ccp(0.5, 0.5))
    -- lb3:setColor(ccc3(134,84,33))
    lb3:setPosition(lbBkg3:getContentSize().width*0.5,lbBkg3:getContentSize().height*0.5)
    lbBkg3:addChild(lb3)

    local function logFun()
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
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth*0.25,25), getlocal("redBag_record"), "newUI_btn5.png", "newUI_btn5.png", logFun, {anchorCcp=ccp(0.5,0), touchNum=4})

    local function drawFun()
        local function realSwitchSubTab(fn, data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.kingBattle then
                FormatItem2(sData.data.kingBattle.reward, true, true)
                if self.parent and self.parent.update then
                    self.parent:update()
                end
                self:updateUI()
            end
        end
        socketHelper:kingBattleOrderGet(realSwitchSubTab)
    end
    local drawBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth*0.75,25), getlocal("ac_ryml_lb31"), "newUI_btn4.png", "newUI_btn4.png", drawFun, {anchorCcp=ccp(0.5,0), touchNum=5})
    self.drawBtn=drawBtn

    if kingBattleVoApi:checkOrderCanReward() then
        self.drawBtn:setEnabled(true)
    else
        self.drawBtn:setEnabled(false)
    end
end

function kingBattleOrderDialogTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.len
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    local curL=kingBattleVoApi:getLevel()<1 and 1 or kingBattleVoApi:getLevel()
    if (idx >= curL-1 and idx<= curL + 5) or (idx >= self.len - 5) then
        self:initCell(cell,idx)
    else
        local function delayshow()
            self:initCell(cell,idx)
        end
        local dly=CCDelayTime:create((math.abs(curL-idx))*0.1)
        local callFunc=CCCallFunc:create(delayshow)
        local seq=CCSequence:createWithTwoActions(dly,callFunc)
        cell:runAction(seq)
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


function kingBattleOrderDialogTab1:initCell(cell,idx, isFenLan)
    local vo=kingBattleVoApi:getAcVo()
    local info=vo.acCfg.gradeList[idx+1]
    if info == nil then
        do return end
    end

    local cellH=self.tvH-5
    local cellBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2), function () end)
    cellBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, cellH))
    cellBkg:setAnchorPoint(ccp(0, 0))
    cellBkg:setOpacity(0)
    cellBkg:setPosition(0,5)
    cell:addChild(cellBkg)

    local cellBkgStr1="kingBattle_order_lvBg.png"
    local needStr,levelStr = getlocal("ac_ryml_lb3",{info.exp}),getlocal("ac_ryml_lb2",{info.grade})
    local needFontSize,levelFontSize = G_getLS(20,16),G_getLS(24,20)
    local needColor,levelColor
    needColor = ccc3(255,205,86)
    levelColor = ccc3(255,255,255)
    if isFenLan == true then
        cellBkgStr1 = "acSjbzl_stagereward.png"
        needStr = getlocal("activity_vipAction_get")
        -- levelStr = getlocal("activity_vipAction_get")

        -- needFontSize = G_getLS(20,18)
        -- levelFontSize = G_getLS(26,20)
        -- needColor = ccc3(255,255,255)
        -- levelColor = ccc3(255,205,86)
    end

    local cellBkg1 = LuaCCScale9Sprite:createWithSpriteFrameName(cellBkgStr1, CCRect(0, 0, 0, 0), function () end)
    cellBkg1:setContentSize(CCSizeMake(131,106))
    cellBkg1:setAnchorPoint(ccp(0, 0))
    cellBkg1:setPosition(self.sx1,0)
    cellBkg:addChild(cellBkg1)

    local needLb=GetTTFLabelWrap(needStr,needFontSize,CCSizeMake(131,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    needLb:setAnchorPoint(ccp(0.5, 0.5))
    needLb:setPosition(cellBkg1:getContentSize().width*0.5,20)
    cellBkg1:addChild(needLb)
    if needColor then
        needLb:setColor(needColor)
    end

    local levelLb=GetTTFLabelWrap(levelStr,levelFontSize,CCSizeMake(131,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    levelLb:setAnchorPoint(ccp(0.5, 0.5))
    levelLb:setPosition(cellBkg1:getContentSize().width*0.5,70)
    cellBkg1:addChild(levelLb)
    -- if levelColor then
    levelLb:setColor(levelColor)
    -- end

    local cellBkg2 = LuaCCScale9Sprite:createWithSpriteFrameName("acSjbzl_jpBg.png", CCRect(10, 10, 1, 1), function () end)
    cellBkg2:setContentSize(CCSizeMake(243,106))
    cellBkg2:setAnchorPoint(ccp(0, 0))
    cellBkg2:setPosition(self.sx2,0)
    cellBkg:addChild(cellBkg2)

    local cellBkg3 = LuaCCScale9Sprite:createWithSpriteFrameName("acSjbzl_ryBg.png", CCRect(10, 10, 1, 1), function () end)
    cellBkg3:setContentSize(CCSizeMake(243,106))
    cellBkg3:setAnchorPoint(ccp(0, 0))
    cellBkg3:setPosition(self.sx3,0)
    cellBkg:addChild(cellBkg3)

    if kingBattleVoApi:getLockState() == 0 then
        G_addScale9Sp(cellBkg3, getCenterPoint(cellBkg3), "BlackAlphaBg.png", CCRect(20, 20, 1, 1), CCSizeMake(G_getW(cellBkg3), G_getH(cellBkg3)), {opacity=255,anchorCcp=ccp(0.5,0.5), childNum=10})
    end

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end

    local iconW=70
    local rdTb1=FormatItem(info.reward1,true,true)
    for k1,v1 in pairs(rdTb1) do
        G_addItem(cellBkg2, self.layerNum, ccp(36+(k1-1)*(iconW+20),cellBkg2:getContentSize().height*0.5), iconW, v1, {showFdj=v1.type=="p", callFun=checkTvScroll, isShowNum=true, touchNum=2,anchorCcp=ccp(0,0.5)})
        if v1.isflash then
            G_addRectFlicker3(cellBkg2,v1.isflash,iconW,iconW,ccp(36+(k1-1)*(iconW+20)+iconW/2,cellBkg2:getContentSize().height*0.5),5)
        end
    end

    local rdTb2=FormatItem(info.reward2,true,true)
    for k2,v2 in pairs(rdTb2) do
        G_addItem(cellBkg3, self.layerNum, ccp(36+(k2-1)*(iconW+20),cellBkg3:getContentSize().height*0.5), iconW, v2, {showFdj=v2.type=="p", callFun=checkTvScroll, isShowNum=true, touchNum=2,anchorCcp=ccp(0,0.5)})
        if v2.isflash then
            G_addRectFlicker3(cellBkg3,v2.isflash,iconW,iconW,ccp(36+(k2-1)*(iconW+20)+iconW/2,cellBkg3:getContentSize().height*0.5),5)
        end
    end


    --领完奖励添加模板
    if kingBattleVoApi:getLevel()>=info.grade and vo.score>0 then
        local getFlag = false
        if vo.lv[idx+1][1]==1 then
            getFlag = true
            local maskBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
            maskBg:setContentSize(CCSizeMake(cellBkg2:getContentSize().width,cellBkg2:getContentSize().height))
            maskBg:setAnchorPoint(ccp(0,0))
            maskBg:setPosition(ccp(0,0))
            cellBkg2:addChild(maskBg)
        end
        
        if vo.lv[idx+1][2]==1 then
            getFlag = true
            local maskBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
            maskBg:setContentSize(CCSizeMake(cellBkg3:getContentSize().width,cellBkg3:getContentSize().height))
            maskBg:setAnchorPoint(ccp(0,0))
            maskBg:setPosition(ccp(0,0))
            cellBkg3:addChild(maskBg)
        end
        
        if getFlag == true then
            local maskBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
            maskBg:setContentSize(CCSizeMake(cellBkg1:getContentSize().width,cellBkg1:getContentSize().height))
            maskBg:setAnchorPoint(ccp(0,0))
            maskBg:setPosition(ccp(0,0))
            cellBkg1:addChild(maskBg)

            local getIcon = CCSprite:createWithSpriteFrameName("newUI_checkFlag_2.png")
            getIcon:setAnchorPoint(ccp(0.5,0.5))
            getIcon:setPosition(ccp(getCenterPoint(cellBkg1).x+40,getCenterPoint(cellBkg1).y+30))
            cellBkg1:addChild(getIcon)
        end
    end
end

function kingBattleOrderDialogTab1:updateFenLan()
    if self.fenLanBar then
        self.fenLanBar:removeFromParentAndCleanup(true)
        self.fenLanBar = nil
    end
    if self.fenLanIndex == nil then
        self.fenLanIndex = 4
    end
    self.fenLanBar = CCSprite:createWithSpriteFrameName("ac_ryml_fenLan_bg.jpg")
    self.fenLanBar:setAnchorPoint(ccp(0.5,0))
    self.fenLanBar:setPosition(G_VisibleSizeWidth* 0.5,100)
    self.bgLayer:addChild(self.fenLanBar)
    self:initCell(self.fenLanBar,self.fenLanIndex,true)
end

function kingBattleOrderDialogTab1:updateUI()
    if self.parent and self.parent:checkCanRefresh() == true then
        if kingBattleVoApi:checkOrderIsActive() == true then
            self.tv:reloadData()
            local recordPoint = self.tv:getRecordPoint()
            local curL=kingBattleVoApi:getLevel()<1 and 1 or kingBattleVoApi:getLevel()
            recordPoint.y=-self.tvH*(self.len-curL)+self.tvHh2-self.tvH
            self.tv:recoverToRecordPoint(recordPoint)

            if kingBattleVoApi:checkOrderCanReward() then
                self.drawBtn:setEnabled(true)
            else
                self.drawBtn:setEnabled(false)
            end
        end
    end
end

function kingBattleOrderDialogTab1:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.report ==nil or #sData.data.report ==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                do return end
            end

            local record={}
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                    desc=getlocal("ac_ryml_lb23")
                  local reward={}
                  local rdTb=FormatItem(v[2][1])
                  for m,n in pairs(rdTb) do
                      table.insert(reward,n)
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
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                do return end
            end
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/kingBattle/kingBattleOrderRewardLogDialog"
            kingBattleOrderRewardLogDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("ac_Gqlh_log"),record,false,self.layerNum+1,confirmHandler,true,10)
        end
    end
    socketHelper:kingBattleOrderLog(callback)
end

function kingBattleOrderDialogTab1:tick()
    if self.tv and self.fenLanIndex then
        local recordPoint=self.tv:getRecordPoint()
        -- print("~~~~~~~~~recordPoint.y: ", recordPoint.y, self.tvH * self.len, self.tvHh2)
        -- print(self.tvHh2 - self.tvH * self.len)
        local maxIndex = math.floor(self.len/5)
        local curIndex = math.ceil((-recordPoint.y - self.tvH)/(self.tvH*5))
        local newIndex = math.min(maxIndex,(maxIndex - curIndex + 1)) * 5 - 1
        -- print("~~~~~~~~~curIndex: ", curIndex, newIndex)
        if newIndex ~= self.fenLanIndex then
            self.fenLanIndex = newIndex
            self:updateFenLan()
        end
    end
end

function kingBattleOrderDialogTab1:dispose()
    self.topSp = nil
    self.fenLanIndex = nil
    G_rp("boatImage/newUI2/newUI_iconFlicker")
end





