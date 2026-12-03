
-- 贸易战 军团护航列车升级小界面
tradeWarTrainUpgradeSD=newSmallDialog:new()

function tradeWarTrainUpgradeSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.closeBtnPic = "newUI_closeBtn3.png"

    return nc
end

function tradeWarTrainUpgradeSD:dispose()

end

function tradeWarTrainUpgradeSD:initOtherParams(params)
    
end

function tradeWarTrainUpgradeSD:initContent()
    
    self.bgLayer:setOpacity(0)
    self.bgLayer:setPositionY(G_VisibleSizeHeight/2+55)
    self.blackTouchCloseBg:setOpacity(255)
    self.closeBtnItem:setPosition(self.dialogWidth-22,495-20)

    local bgSp = G_addSp_noPlist(self.bgLayer, "public/tradeWar/tradeWar_trainUpgradeBg.png", ccp(self.dialogWidth/2,self.dialogHeight/2), {anchorCcp=ccp(0.5,0.5), childNum=1})

    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth-35, self.dialogHeight-180), getlocal("tradeWar_aTradeUpgradeTitle"), G_getLS(38,28), 240,{anchorCcp=ccp(1,0.5),lbType="right",lbTypeV="center",childNum=2,fColor=G_ColorBlack})

    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth-35, self.dialogHeight-245), getlocal("tradeWar_aTradeUpgradeDesc",{tradeWarVoApi:getCfg("fastspeed")*100}), G_getLS(22,18), 290,{anchorCcp=ccp(1,0.5),lbType="right",lbTypeV="center",childNum=2})

    local rwdTitleLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth-205, self.dialogHeight-290), getlocal("tradeWar_aTradeUpgradeRwd"), G_getLS(20,16), 290,{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top",childNum=2,fColor=G_weakWarningColor})

    local tvWidth, tvHeight = 400, 160
    local oneRowNum = 5
    local cellHeight = 80
    local posXTb = G_getIconSequencePosx(2,cellHeight,tvWidth/2,oneRowNum)
    local rwdTb = FormatItem(tradeWarVoApi:getCfg("fastshow"), nil, true)
    if acBjhhVoApi and acBjhhVoApi:isOpen() == true then
        local acAddRwd = FormatItem(tradeWarVoApi:getCfg("acfastshow"), nil, true)
        if acAddRwd then
            local rwdNum = #acAddRwd
            for i = rwdNum, 1, -1 do
                local item = acAddRwd[i]
                if item then
                    table.insert(rwdTb, 1, item)
                end
            end
        end
    end
    local cellNum = math.ceil(SizeOfTable(rwdTb)/oneRowNum)
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(tvWidth, cellHeight+10)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end

            for k = 1, oneRowNum, 1 do
                local cellIdx = idx * oneRowNum + k
                local item = rwdTb[cellIdx]
                if item then
                    local iconSp = G_addItem(cell, self.layerNum, ccp(posXTb[k],cellHeight/2), cellHeight-10, item, {anchorCcp=ccp(0.5,0.5),touchNum=3,childNum=1,showFdj=true,isHideInfoPanelNum=true,callFun=checkTvScroll})
                    if tradeWarVoApi:checkIsNewReward(item) == true then
                        G_addSp(iconSp, ccp(0, G_getH(iconSp)), "newUI_icon_new.png", {noTouch=true, anchorCcp=ccp(0.25, 0.75), childNum=10, scale=0.8})
                    end
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local tvPosY = 100
    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth, tvHeight),nil)
    listTv:setPosition(self.dialogWidth-tvWidth,tvPosY)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    listTv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(listTv,10)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {tvHeight+tvPosY, tvPosY}, 6}

    local isUS = (kingBattleVoApi:getPlatId() == "ship_us")
    local giftId = G_isGermony() == true and 2 or 1
    if isUS == true then
        giftId = 3
    end
    local price = tradeWarVoApi:getCfg("gear")[giftId]

    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local status, leftTime = tradeWarVoApi:getAllianceTradeStatus()
        if status == 1 then 
            if leftTime < 30 then
                G_showTipsDialog(getlocal("tradeWar_aTradePrompt13"))
                do return end
            end
        else
            do return end
        end

        self:close()
        G_closeAllCommonDialog()
        
        local product_name = (zgmatchCfg.tradeWar+price-1).."_"..giftId
        if G_curPlatName() == "0" then
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    G_showTipsDialog(getlocal("alien_tech_upgrade_success"))
                end
            end
            socketHelper:tradeWar_aTradeUpgrade(requestCallBack,product_name)
        else
            G_gotoPay(price,product_name,3)
        end
    end

    local moneyNum,mType = G_getMoneyName(price)
    if isUS == true then
        moneyNum = G_getMoneyName(price)
    end
    local btnItem, btnMenu, btnLb = G_addBtn(self.bgLayer, self.layerNum, ccp(420,55), getlocal("ac_dybjj_lb1",{moneyNum,mType}), "tradeWar_trainUpgradeBtn.png","tradeWar_trainUpgradeBtn.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=10, touchNum=8})
    btnLb:setColor(G_ColorBlack)
end



