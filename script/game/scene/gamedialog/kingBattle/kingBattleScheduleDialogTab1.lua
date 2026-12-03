-- 王者之争 赛程表 小组赛
kingBattleScheduleDialogTab1={}
function kingBattleScheduleDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.teamTurnSelect = 1 -- 默认显示第几轮

	return nc
end

function kingBattleScheduleDialogTab1:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
    self.teamTurnSelect = kingBattleVoApi:getTeamScheduleTurn()
	self:initTurnTab()
	return self.bgLayer
end

function kingBattleScheduleDialogTab1:initTurnTab()
    local tabNum = 3
    local layerTb = {}
    local tabItemTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        if layerTb[tag] == nil then
            local layer = CCLayer:create()
            layer:setContentSize(CCSizeMake(G_SW, G_SH))
            if self.teamTurnSelect == tag then
                layer:setPosition(0,0)
                layer:setVisible(true)
            else
                layer:setPosition(-999,-999)
                layer:setVisible(false)
            end
            self.bgLayer:addChild(layer)
            self:initTabLayer(layer,tag)
            layerTb[tag] = layer
        end
        if self.teamTurnSelect ~= tag then
            for k,v in pairs(tabItemTb) do
                local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
                if v:getTag()==tag then
                    v:setEnabled(false)
                    self.teamTurnSelect = tag
                    if tabBtnLabel then
                        tabBtnLabel:setColor(self.parent:getTabLbColor(2))
                    end
                else
                    v:setEnabled(true)
                    if tabBtnLabel then
                        tabBtnLabel:setColor(self.parent:getTabLbColor(1))
                    end
                end
            end
            for k,v in pairs(layerTb) do
                if k == tag then
                    v:setPosition(0,0)
                    v:setVisible(true)
                else
                    v:setPosition(-999,-999)
                    v:setVisible(false)
                end
            end
        end
    end
    local pic1, pic2="RankBtnTab.png", "RankBtnTab_Down.png"
    local posXTb = G_getIconSequencePosx(2,142,G_SW/2,tabNum)
    local tabArray = CCArray:create()
    for k = 1, tabNum, 1 do

        local selectN = CCSprite:createWithSpriteFrameName(pic1)
        local selectS = CCSprite:createWithSpriteFrameName(pic2)
        local selectD = CCSprite:createWithSpriteFrameName(pic2)
        local tabItem = CCMenuItemSprite:create(selectN,selectS,selectD)
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setAnchorPoint(ccp(0.5,0.5))
        tabItem:setPosition(posXTb[k],G_SH-170)
        tabItem:setTag(k)
        tabItem:setEnabled(k~=self.teamTurnSelect)
        tabArray:addObject(tabItem)

        G_addWrapLb(tabItem, ccp(G_getW(tabItem)/2,G_getH(tabItem)/2), getlocal("lldj_zhuti_name_1",{k}), G_getLS(22,18), G_getW(tabItem), {fColor=k==self.teamTurnSelect and self.parent:getTabLbColor(2) or self.parent:getTabLbColor(1), tag = 31, anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        tabItemTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(tabMenu,1)

    onClickTab(self.teamTurnSelect)
end

function kingBattleScheduleDialogTab1:getWinnerIdx(cellData,turn)
    local winner = nil
    local status = kingBattleVoApi:getStatus()
    local flag = false
    if (status > 20 or status == 3) then
        flag = true
    elseif kingBattleVoApi:getTeamScheduleTurn() > turn then
        flag = true
    end
    if flag == true then
        for k, v in pairs(cellData) do
            if v[7 + turn] == 1 then
                winner = k
            end
        end
        -- local score1, score2 = 0, 0
        -- local power1, power2 = 0, 0
        -- for k, v in pairs(cellData) do
        --     if k == 1 then
        --         score1 = v[7] or 0
        --         power1 = v[6] or 0
        --     else
        --         score2 = v[7] or 0
        --         power2 = v[6] or 0
        --     end
        -- end
        -- if score1 > score2 then
        --     winner = 1
        -- elseif score1 == score2 then
        --     if power1 > power2 then
        --         winner = 1
        --     elseif power1 == power2 then
        --         winner = nil
        --     else
        --         winner = 2
        --     end
        -- else
        --     winner = 2
        -- end
    end
    return winner
end

function kingBattleScheduleDialogTab1:initTabLayer(layer,turn)
    local posY = G_SH-220
    local st, et = kingBattleVoApi:getTeamMatchDate(turn,true)
    local dateStr = getlocal("lldj_zhuti_name_1",{turn}) .. " " .. G_getDateStr(st) .. " ~ " .. G_getDateStr(et)
    G_addWrapLb(layer, ccp(G_SW/2,posY), dateStr, 22, 500, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="top"})

    local cellWidth = G_SW
    local cellHeight = 140
    local function tvCallBack(handler, fn, idx, cel)
        if fn=="numberOfCellsInTableView" then
            return 32
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
        
            local cell=CCTableViewCell:new()
            cell:autorelease()
    
            local teamIdx = math.floor(idx / 2) -- 转换ABCDEF..组
            local cellData = kingBattleVoApi:getTeamScheduleData(turn,idx+1)
    
            local cellBg = G_addScale9Sp(cell, ccp(cellWidth/2,cellHeight/2), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(cellWidth-40, cellHeight-20), {anchorCcp=ccp(0.5,0.5), childNum=1} )
            cellBg:setOpacity(0)
    
            local bgWidth,bgHeight = G_getW(cellBg), G_getH(cellBg)
            local leftBgSp = G_addSp(cellBg, ccp(bgWidth/2+31, bgHeight/2), "kingBattle_sche_cellBgW2.png", {scale=1.2, flipX=true, flipY=true, noTouch=true, anchorCcp=ccp(1, 0.5), childNum=0})
            local rightBgSp = G_addSp(cellBg, ccp(bgWidth/2-31, bgHeight/2), "kingBattle_sche_cellBgW1.png", {scale=1.2, noTouch=true, anchorCcp=ccp(0, 0.5), childNum=0})
            G_addSp(cellBg, ccp(bgWidth/2, bgHeight/2), "kingBattle_sche_vs.png", {scale=0.6, noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
            G_addWrapLb(cellBg, ccp(bgWidth/2, bgHeight/2+19), getlocal("kingBattle_scheduleTeamName",{kingBattleVoApi:getTeamKeyByIdx(teamIdx)}), G_getLS(28,22), 80, {fColor=ccc3(252,227,117), anchorCcp=ccp(0.5,0), childNum=1, lbType="center", lbTypeV="bottom"})
            
            for k=1,2,1 do
                local aData = {}
                if cellData and cellData[k] then
                    aData = cellData[k]
                end
                local winnerId = self:getWinnerIdx(cellData,turn)
                if winnerId ~= nil and k == 1 then
                    if winnerId == 1 then
                        rightBgSp:setColor(ccc3(161,161,161))
                    elseif winnerId == 2 then
                        leftBgSp:setColor(ccc3(161,161,161))
                    end
                end
                local allianceInfo = kingBattleVoApi:getScheduleAllianceInfo(aData)
                local allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(allianceInfo[5][1],allianceInfo[5][2],allianceInfo[5][3],allianceInfo[5][4],1)
                if allianceSp and allianceInfo[1] ~= "-" then
                    local midW=G_getW(allianceSp)*0.5
                    local scale=(bgHeight+5)/G_getH(allianceSp)
                    local sx=k==1 and midW*scale+20 or bgWidth-midW*scale-20
                    allianceSp:setScale(scale)
                    allianceSp:setAnchorPoint(ccp(0.5, 0.5))
                    allianceSp:setPosition(sx, bgHeight*0.5-5)
                    cellBg:addChild(allianceSp, 1)
    
                    allianceIcon:setAnchorPoint(ccp(0.5,0.5))
                    allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
                    allianceSp:addChild(allianceIcon,1)
    
                    G_addSp(allianceSp, ccp(midW, G_getH(allianceSp)+12), "alliancePole.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=-1})

                    if winnerId == k then
                        local posX = k == 1 and G_getPx(allianceSp)-midW*scale+10 or G_getPx(allianceSp)+midW*scale-10
                        G_addSp(cellBg, ccp(posX, bgHeight-10), "kingBattle_win_flag.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=10})
                    end
                end
                
                local fontSize = G_getLS(18,16)
                local platAndServerLb = G_addWrapLb(cellBg, ccp(bgWidth/2+math.pow(-1,k)*50, bgHeight-2), allianceInfo[1], fontSize, 130, {anchorCcp=ccp(k%2==1 and 1 or 0,1), childNum=1, lbType=k%2==1 and "left" or "right", lbTypeV="top"})
                local nameLb = G_addWrapLb(cellBg, ccp(G_getPx(platAndServerLb), G_getPy(platAndServerLb)-G_getH(platAndServerLb)-5), allianceInfo[2], fontSize, G_getW(platAndServerLb), {anchorCcp=ccp(k%2==1 and 1 or 0,1), childNum=1, lbType=k%2==1 and "left" or "right", lbTypeV="top"})
                local powerLb = G_addWrapLb(cellBg, ccp(G_getPx(platAndServerLb), G_getPy(nameLb)-G_getH(nameLb)-5), getlocal("alliance_info_power")..FormatNumber(allianceInfo[3]), fontSize, G_getW(platAndServerLb), {anchorCcp=ccp(k%2==1 and 1 or 0,1), childNum=1, lbType=k%2==1 and "left" or "right", lbTypeV="top"})
                local scoreLb = G_addWrapLb(cellBg, ccp(G_getPx(platAndServerLb), G_getPy(powerLb)-G_getH(powerLb)-5), getlocal("ac_Hfdz_task_tab2_lb5",{""})..FormatNumber(allianceInfo[4]), fontSize, G_getW(platAndServerLb), {anchorCcp=ccp(k%2==1 and 1 or 0,1), childNum=1, lbType=k%2==1 and "left" or "right", lbTypeV="top"})
            end
    
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth, posY-30-10),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setPosition(0,10)
    tv:setMaxDisToBottomOrTop(50)
    layer:addChild(tv)
end

function kingBattleScheduleDialogTab1:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
