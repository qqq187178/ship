-- 王者之争 科技 techType： 1=军团科技 2=服务器科技 3=个人科技
kingBattleTechDialogTab1={}
function kingBattleTechDialogTab1:new(techType)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.techType = techType

    if techType == 3 then
        G_ap("public/kingBattle/kingBattleImage5")
    end

	return nc
end

function kingBattleTechDialogTab1:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTabLayer()
	return self.bgLayer
end

function kingBattleTechDialogTab1:initTabLayer()
    local bgSp = G_addSp_noPlist(self.bgLayer, "public/kingBattle/kingBattle_banner3.png", ccp(0,G_SH-76), {anchorCcp=ccp(0,1), childNum=0})
    G_addScale9Sp(self.bgLayer, ccp(0, G_SH-76), "kingBattle_topBlack.png", CCRect(0, 0, 40, 194), CCSizeMake(G_SW, 194), {anchorCcp=ccp(0,1), childNum=0}) 

    local posY = G_SH-175
    local st = kingBattleVoApi:getMatchSt()
    local dateCfg = kingBattleVoApi:getTechCfg("techOpenLimit")
    local dateStr = G_getDateStr(st+(dateCfg[1]-1)*kingBattleVoApi:getOneDayTimes()) .. " ~ " .. G_getDateStr(st+dateCfg[2]*kingBattleVoApi:getOneDayTimes())
    local dateLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2,posY), dateStr, 22, 500, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="top"})

    self.cellWidth = G_SW
    self.dataList = kingBattleVoApi:getTechCfg("techMap")[self.techType]
    self.cellNum = SizeOfTable(self.dataList)
    self.cellHeight = 140
    self.tvHeight = self.cellHeight * self.cellNum + 30
    self.posXTb = {80,150,230,320,410,490,560}
    if self.techType == 3 then -- 整体右移
        for k, v in pairs(self.posXTb) do
            self.posXTb[k] = v + 25
        end
    end
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_getPy(dateLb)-G_getH(dateLb)/2-20-60),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,60)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    local coinBgSp = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 35), "newUI_title_bkg1.png", CCRect(30, 0, 30, 30), CCSizeMake(180, 30), {anchorCcp=ccp(0.5, 0.5), childNum=10})  
    self.coinItem = kingBattleVoApi:getTechUsePropItem(self.techType)
    local itemWidth = 30
    local itemSp = G_addItem(coinBgSp, self.layerNum, ccp(20,G_getH(coinBgSp)/2), itemWidth, self.coinItem, {isNoBg=true,isShowNum=false,anchorCcp=ccp(0,0.5)})
    local lbPosX = G_getPx(itemSp)+itemWidth+5
    self.coinLeftNum = G_addWrapLb(coinBgSp, ccp(lbPosX,G_getPy(itemSp)), FormatNumber(kingBattleVoApi:getPropNum(self.coinItem.key)), 18, G_getW(coinBgSp)-lbPosX-25, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", lbTypeV="center"})

    self:focusPos()

    if self.techType == 3 and base.tjlb == 1 and kingBattleVoApi:checkHasTjlb() == true then
        local function showBoxHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            G_closeAllCommonDialog()
            mainUiQuickBtn:showDailyHappy("tjlb")
        end
        local boxItem = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-70,150), nil, "tjlb_enterIcon.png","tjlb_enterIcon.png", showBoxHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=10, touchNum=8})
        G_addOneEff(boxItem, ccp(G_getW(boxItem)/2, G_getH(boxItem)/2+15), 9, "ac_xzzz_tjlbEff", {anchorCcp=ccp(0.5, 0.5),delay=0.1,startIdx=0,blendInfo={GL_SRC_ALPHA, GL_ONE},scale=1})
    end
end

function kingBattleTechDialogTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.tvHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local iconList = {}
        local posY = self.cellHeight / 2 + 30
        for i=1,self.cellNum,1 do
            local tb = self.dataList[i]
            for k,v in pairs(tb) do
                if v ~= "" then
                    local status = kingBattleVoApi:getTechStatus(v)
                    local techCfg = kingBattleVoApi:getTechDetailCfg(v)
                    local function clickIconHandler()
                        if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            local function operateCallBack()
                                self:refreshTv(true)
                            end
                            kingBattleVoApi:showTechLevelUpSD(self.layerNum+1,self.techType,v,operateCallBack)
                        end
                    end
                    local iconBgSp = G_addSp(cell, ccp(self.posXTb[k], posY), "kingBattle_techBg"..techCfg.iconBg..".png", {callFun=clickIconHandler, layerNum=self.layerNum, touchNum=3, anchorCcp=ccp(0.5, 0.5), childNum=2})
                    if status==0 then
                        iconBgSp:setVisible(false)
                        G_addSp(cell, ccp(self.posXTb[k], posY), "kingBattle_techBg"..techCfg.iconBg..".png", {isGray=status==0, anchorCcp=ccp(0.5, 0.5), childNum=2})
                    end
                    local iconSp = G_addSp(cell, ccp(self.posXTb[k], posY), techCfg.icon, {isGray=status==0, noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=3})
                    iconList[v] = iconBgSp

                    if techCfg and techCfg.preTech then
                        for kk,vv in pairs(techCfg.preTech) do
                            local preIconBg = iconList[vv]
                            if preIconBg then -- 找到icon，开始连线
                                local lineSp = G_addSp(cell, ccp(self.posXTb[k], posY), "kingBattle_techLine.png", {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=1})
                                local p1 = ccp(G_getPx(iconBgSp),G_getPy(iconBgSp))
                                local p2 = ccp(G_getPx(preIconBg),G_getPy(preIconBg))
                                local angle,len = getR(p1, p2)
                                lineSp:setScaleX(len/G_getW(lineSp))
                                lineSp:setRotation(angle-90)
                            end
                        end
                    end

                    if status == 0 then
                        G_addSp(cell, ccp(self.posXTb[k], posY), "newUI_lock.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=5})
                    else
                        -- 当前科技等级
                        local lvBgSp = G_addSp(cell, ccp(self.posXTb[k], posY-G_getH(iconBgSp)/2+25), "newUI_label_blackBg1.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=4})
                        lvBgSp:setScaleX(1.2)
                        lvBgSp:setScaleY(2)
                        local lv, curExp = kingBattleVoApi:getTechLvAndExp(v)
                        local lvStr = G_LV() .. lv
                        if status == 3 then
                            lvStr = lvStr .. "\n" .. getlocal("donatePointMax")
                        else
                            lvStr = lvStr .. "\n" .. getlocal("ac_redbagback_lb3",{curExp,techCfg.upNums[lv + 1]})
                        end
                        local lvLb = G_addWrapLb(cell, ccp(self.posXTb[k],G_getPy(lvBgSp)-G_getH(lvBgSp)), lvStr, 18, 120, {anchorCcp=ccp(0.5,0.5), childNum=5, lbType="center", lbTypeV="center"})
                    end

                    if kingBattleVoApi:checkTechIsFocus(v) == true then
                        G_addSp(cell, ccp(self.posXTb[k]+45, posY+25), "kingBattle_bet_flag.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=5})
                    end
                end
            end

            if self.techType == 3 then
                local score = trioWarVoApi:getHistoryScore()
                local cfg = kingBattleVoApi:getTechCfg("persTechList")[i]
                local lastCfg = kingBattleVoApi:getTechCfg("persTechList")[i-1]
                local lastNeedScore = lastCfg == nil and 0 or lastCfg.needScore
                
                local barHeight = i == 1 and self.cellHeight/2 or self.cellHeight

                local barBg = G_addScale9Sp(cell, ccp(30, posY), "kingBattle_techBarBg.png", CCRect(0, 0, 15, 20), CCSizeMake(15, barHeight), {anchorCcp=ccp(0.5, 1), childNum=1} )

                local percent = (score - lastNeedScore) / (cfg.needScore - lastNeedScore)
                if percent > 1 then
                    percent = 1
                end

                if score > lastNeedScore or score  == cfg.needScore then
                    local barSp = G_addSp(cell, ccp(G_getPx(barBg), G_getPy(barBg)-G_getH(barBg)), "kingBattle_techBar.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=2})
                    barSp:setScaleY((percent*barHeight)/20)
                end

                if score >= lastNeedScore and score < cfg.needScore then
                    local curScoreBg = G_addSp(cell, ccp(G_getPx(barBg)+G_getW(barBg)/2+5, G_getPy(barBg)-G_getH(barBg)+percent*barHeight), "kingBattle_techScoreBg.png", {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=4})
                    G_addLb(curScoreBg, ccp(35,G_getH(curScoreBg)/2), score, 20, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="center"})
                end

                local pointPic = "kingBattle_techPoint"..(percent >= 1 and 2 or 1)..".png"
                local pointSp = G_addSp(cell, ccp(G_getPx(barBg), posY), pointPic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=3})

                G_addLb(pointSp, ccp(G_getW(pointSp)/2, G_getH(pointSp)/2), cfg.needScore, 18, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
            end

            posY = posY + self.cellHeight
        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function kingBattleTechDialogTab1:refreshTv(recordPos)
    if self.parent and self.parent:checkCanRefresh() == true then
        G_showLoginLoading()
        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            if recordPos == true then
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
        G_cancleLoginLoading()
    end
end

function kingBattleTechDialogTab1:refreshCoinNum()
    if G_isNull(self.coinLeftNum) == false then
        self.coinLeftNum:setString(FormatNumber(kingBattleVoApi:getPropNum(self.coinItem.key)))
    end
end

function kingBattleTechDialogTab1:focusPos()
    if self.parent and self.parent:checkCanRefresh() == true then
        local recordPoint = self.tv:getRecordPoint()
        local focusTechKey = kingBattleVoApi:getFocusTechKey()
        for i=1,self.cellNum,1 do
            local tb = self.dataList[i]
            for k,v in pairs(tb) do
                if G_checkIsSameString(v,focusTechKey) == true then
                    local rowNum = i
                    if rowNum > 6 then
                        rowNum = 6
                    elseif rowNum < 3 then
                        rowNum = 1
                    end
                    recordPoint.y = -(rowNum-1)*self.cellHeight
                    self.tv:recoverToRecordPoint(recordPoint)
                    do return end
                end
            end
        end
        recordPoint.y = 0
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function kingBattleTechDialogTab1:tick()
    self:refreshCoinNum()
end

function kingBattleTechDialogTab1:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

    if self.techType == 3 then
        G_rp("public/kingBattle/kingBattleImage5")
    end

	self = nil
end
