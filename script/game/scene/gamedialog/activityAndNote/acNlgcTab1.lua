acNlgcTab1=commonDialog:new()

function acNlgcTab1:new(callFun)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.callFun=callFun

    G_ap("public/acXwlk/acXwlkImage")
    return nc
end

function acNlgcTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acNlgcTab1:initTableView()
    local vo=acNlgcVoApi:getAcVo()
    local acVo=acNlgcVoApi:getAcVo()
    local cfg=vo.acCfg

    local backSprite = G_addSp_noPlist(self.bgLayer, "public/acNlgc/acNlgc_bkg_1.jpg", ccp(G_SW/2,G_SH-85), {anchorCcp=ccp(0.5,1), childNum=0})

    local bkgW=backSprite:getContentSize().width
    local bkgH=backSprite:getContentSize().height

    local vo = acNlgcVoApi:getAcVo()

    local activeTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-180), getlocal("activity_timeLabel"), G_getLS(22,18), 450, {anchorCcp=ccp(0.5,0), childNum=5, lbType="center", lbTypeV="bottom", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb),G_SH-180-2), activityVoApi:getActivityTimeStr(vo.st, vo.et), G_getLS(22,18), G_getW(activeTimeLb), {anchorCcp=ccp(0.5,1), childNum=5, lbType="center", lbTypeV="top", isBold=true})

    local desLabel = G_LabelTableView(CCSizeMake(400,70),getlocal("ac_nlgc_desc",{cfg.diamondRatio}),G_getLS(20,16),kCCTextAlignmentLeft,ccc3(211,199,92),nil,kCCVerticalTextAlignmentCenter)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    desLabel:setMaxDisToBottomOrTop(50)
    desLabel:setAnchorPoint(ccp(0, 0))
    desLabel:setPosition(ccp(15, 0))
    backSprite:addChild(desLabel,1)

    local propBgSp = G_addScale9Sp(backSprite, ccp(G_getW(backSprite)-10, 10), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(110, 30), {anchorCcp=ccp(1, 0), opacity=255})

    local propIconSp = G_addSp(propBgSp, ccp(0, G_getH(propBgSp)/2), "ac_nlgc_item_icon.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.5})

    local eneryLb = G_addLb(propBgSp, ccp(60, G_getH(propBgSp)/2), vo.enery, G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1, isBold=true})
    self.eneryLb = eneryLb

    local paramTb = {}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-15, G_SH-180), 2, "ac_nlgc_info", {touchNum=7,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=5})

    self.len=#cfg.taskList
    self.tvH=165
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_SH-410-100),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,100))
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(tv)
    self.tv=tv

    G_addScale9Sp(self.bgLayer, ccp(0, G_SH-405), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 0), opacity=0, layerNum=self.layerNum, touchNum=5})

    G_addScale9Sp(self.bgLayer, ccp(0, 105), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 1), opacity=0, layerNum=self.layerNum, touchNum=5})

    local function gotoHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.callFun then
            self:callFun()
        end
    end
    local gotoItem = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW/2,50), getlocal("ac_nlgc_lab5"), "newUI_btn18.png", "newUI_btn18.png", gotoHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(22,18)})

    -- self:updateUI()
end

function acNlgcTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.len
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_SW,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acNlgcVoApi:getAcVo()
    local cfg=vo.acCfg
    local info=cfg.taskList[idx+1]
    local drawEdNum=vo.rd[idx+1]
    local maxDrawNum=info.limit
    local lastDrawNum=maxDrawNum-drawEdNum
    local curNum=math.min(vo.gems,info.diamond)
    local maxNum=info.diamond
    local canDrawNum=math.min(math.floor(vo.gems/info.diamond)-drawEdNum,maxDrawNum-drawEdNum)

    local cellH=self.tvH-5
    local cellBkg = G_addSp(cell, ccp(G_SW/2, self.tvH/2), "acXwlk_taskCellBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    local titleStr=""
    if cfg.types==1 then
        if info.cycle==1 then
            titleStr="ac_nlgc_lab1"
        else
            titleStr="ac_nlgc_lab2"
        end
    else
        if info.cycle==1 then
            titleStr="ac_nlgc_lab3"
        else
            titleStr="ac_nlgc_lab4"
        end
    end
    local titleLb = G_addWrapLb(cellBkg, ccp(10,G_getH(cellBkg)-21), getlocal(titleStr,{curNum,maxNum}), G_getLS(20,16), 500, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", isBold=true})

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end

    local iconW=80
    local item=vo.item
    local rd=FormatItem(item)[1]
    rd.num=info.reward
    local icon, iconScale = G_getItemIcon(rd, iconW, true, self.layerNum, checkTvScroll,nil,nil,nil,nil,true)
    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    icon:setAnchorPoint(ccp(0, 0.5))
    icon:setPosition(20,60)
    cellBkg:addChild(icon)

    local function gotoFun(tag,object)
        if checkTvScroll()==true then
            -- G_goToDialog(shopTb.type,self.layerNum+1,true)
        end
    end

    local function drawFun(tag,object)
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.nlgc and self and self.bgLayer then
                G_dadian2("ac_nlgc_"..tag,canDrawNum)
                acNlgcVoApi:updateData(sData.data.nlgc)
                G_dayin(sData.data.nlgc.r)
                FormatItem2(sData.data.nlgc.r,true,true)
                self:updateUI()
            end
        end
        if checkTvScroll()==true then
            socketHelper:nlgc_reward(tag,canDrawNum,realSwitchSubTab)
        end
    end
    
    local btnStr, btnFlag = getlocal("activity_fqdzz_get_rank_reward"), false
    if canDrawNum > 0 then
        btnStr = getlocal("activity_fqdzz_get",{canDrawNum})
        btnFlag = true
    elseif lastDrawNum < 1 then
        btnStr = getlocal("activity_hadReward")
    end
    local buyItem = GetButtonItem6("newUI_btn5.png",drawFun,btnStr,G_getLS(20,16))
    buyItem:setAnchorPoint(ccp(0.5,0.5))
    buyItem:setPosition(G_SW-120,55)
    buyItem:setEnabled(btnFlag)
    buyItem:setTag(idx+1)

    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(0,0)
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    cellBkg:addChild(buyBtn)

    if idx==0 then
        G_addLb(cellBkg, ccp(G_SW-120, 97), getlocal("ac_redbagback_lb3",{lastDrawNum,maxDrawNum}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1})
    end

    return cell
  elseif fn=="ccTouchBegan" then
    return true
  elseif fn=="ccTouchMoved" then
  elseif fn=="ccTouchEnded"  then
  end
end

function acNlgcTab1:updateUI()
    local acVo = acNlgcVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)

            self.eneryLb:setString(acVo.enery)
        end
    end
end

function acNlgcTab1:dispose()
    G_rj("public/acNlgc/acNlgc_bkg_1.jpg")
    G_rp("public/acXwlk/acXwlkImage")
end





