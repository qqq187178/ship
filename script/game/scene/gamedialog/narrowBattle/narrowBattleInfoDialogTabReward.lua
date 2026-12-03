-- 狭路相逢 奖励展示
narrowBattleInfoDialogTabReward={}
function narrowBattleInfoDialogTabReward:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.selectTabIdx = 1
    nc.selectGradeIdx = narrowBattleVoApi:getMyGrade() -- 默认显示当前段位

    require "luascript/script/componet/pageDialog"
    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/narrowBattle/narrowBattleImage4")
    G_ap("public/narrowBattle/narrowBattleImage_grade1")
    G_ap("public/narrowBattle/narrowBattleImage_grade2")
	return nc
end

function narrowBattleInfoDialogTabReward:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initSubTab()
	return self.bgLayer
end

function narrowBattleInfoDialogTabReward:initSubTab()

    local tabNum = 2
    local layerTb = {}
    local tabItemTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        if layerTb[tag] == nil then
            local layer = CCLayer:create()
            layer:setContentSize(CCSizeMake(G_SW, G_SH))
            if self.selectTabIdx == tag then
                layer:setPosition(0,0)
                layer:setVisible(true)
            else
                layer:setPosition(-9999,-9999)
                layer:setVisible(false)
            end
            self.bgLayer:addChild(layer)
            self:initTabLayer(layer,tag)
            layerTb[tag] = layer
        end
        if self.selectTabIdx ~= tag then
            for k,v in pairs(tabItemTb) do
                local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
                if v:getTag()==tag then
                    v:setEnabled(false)
                    self.selectTabIdx = tag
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
                    v:setPosition(-9999,-9999)
                    v:setVisible(false)
                end
            end
        end
    end
    local pic1, pic2="newUI_tab_blue1_2.png", "newUI_tab_blue1_1.png"
    local posXTb = G_getIconSequencePosx(2,300,G_SW/2,tabNum)
    local tabArray = CCArray:create()
    for k = 1, tabNum, 1 do

        local selectN = CCSprite:createWithSpriteFrameName(pic1)
        local selectS = CCSprite:createWithSpriteFrameName(pic2)
        local selectD = CCSprite:createWithSpriteFrameName(pic2)
        local tabItem = CCMenuItemSprite:create(selectN,selectS,selectD)
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setAnchorPoint(ccp(0.5,0.5))
        tabItem:setPosition(posXTb[k],G_SH-185)
        tabItem:setTag(k)
        tabItem:setEnabled(k~=self.selectTabIdx)
        tabArray:addObject(tabItem)

        local tabStr = k == 1 and getlocal("crossDrill_btn3") or getlocal("heroTrial_task_rewardTitle")
        G_addWrapLb(tabItem, ccp(G_getW(tabItem)/2,G_getH(tabItem)/2), tabStr, G_getLS(22,18), G_getW(tabItem), {fColor=k==self.selectTabIdx and self.parent:getTabLbColor(2) or self.parent:getTabLbColor(1), tag = 31, anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        tabItemTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-9)
    self.bgLayer:addChild(tabMenu,1)

    onClickTab(self.selectTabIdx)
end

function narrowBattleInfoDialogTabReward:initTabLayer(layer,tabIdx)
    
    local startPosX = G_SH-210
    local jpgPic
    local tv = nil
    local headerLbPosXTb = {60,210,455}
    if tabIdx == 1 then -- 段位奖励
        jpgPic = "public/narrowBattle/narrow_bkg_4.jpg"
        local cfg = narrowBattleVoApi:getCfg("groupRankList")
        local layerList = {}
        for k, v in pairs(cfg) do
            local tmpLayer = self:getPageLayer(k)
            tmpLayer:setPosition(0, startPosX-300)
            layer:addChild(tmpLayer, 1)
            layerList[k] = tmpLayer
        end
        local pageTd = pageDialog:new()
        local function onPage(topage)
            self.selectGradeIdx = topage
            if G_isNull(self.bgLayer) == false then
                G_showLoginLoading()
                if tv then
                    tv:reloadData()
                end
                G_cancleLoginLoading()
            end
        end
        pageTd:create("panelItemBg.png", CCSizeMake(G_SW, 300), CCRect(20, 20, 10, 10), layer, ccp(0, startPosX-300), self.layerNum, self.selectGradeIdx, layerList, false, true, onPage, ccp(40, startPosX-300/2), ccp(G_SW - 40, startPosX-300/2), nil, -(self.layerNum-1)*20-6, CCRectMake(G_SW/2, startPosX-150, G_SW, 300), "narrow_arrow_left.png")

        local headerBgSp = G_addScale9Sp(layer, ccp(G_SW/2, startPosX-305), "newUI_bkg9.png", CCRect(14, 14, 2, 2), CCSizeMake(G_SW - 16, G_getLS(30,60)), {anchorCcp=ccp(0.5, 1), childNum=10})
        for i = 1, #headerLbPosXTb, 1 do
            G_addWrapLb(headerBgSp, ccp(headerLbPosXTb[i],G_getH(headerBgSp)/2), getlocal("narrowBattle_gradeRwdHeader"..i), G_getLS(20,16), 100, {anchorCcp=ccp(0.5,0.5), childNum=10, lbType="center", lbTypeV="center"})
        end
    else -- 击杀奖励
        jpgPic = "public/narrowBattle/narrow_bkg_5.jpg"
        G_addWrapLb(layer, ccp(G_SW/2,startPosX-40), getlocal("aiTroops_lb28"), G_t4, G_SW-100, {fColor=G_ColorWhite, anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        G_addLabelView(layer, self.layerNum, ccp(50,startPosX-290), CCSizeMake(G_SW-100,230), getlocal("narrowBattle_killRuleDesc"), {fontsize=G_getLS(20,16), lbType="left",touchNum=6})
    end

    G_addSp_noPlist(layer, jpgPic, ccp(G_SW/2,startPosX-300), {layerNum=self.layerNum, anchorCcp=ccp(0.5,0), childNum=0,touchNum=5})

    local tvHeight = tabIdx == 1 and startPosX-300-G_getLS(50,80) or startPosX-300-10
    local cellHeight = tabIdx == 1 and 115 or 195
    
    local function tvCallBack(handler, fn, idx, cel)
        if fn=="numberOfCellsInTableView" then
            return tabIdx == 1 and self:getGradeRewardCellNum() or self:getKillRewardCellNum()
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(G_SW, cellHeight)
        elseif fn=="tableCellAtIndex" then
        
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end
            
            local cellIdx = idx + 1

            if tabIdx == 1 then
                local cfg = narrowBattleVoApi:getCfg("groupRankList")[self.selectGradeIdx][cellIdx]
                local cellBg = G_addSp(cell, ccp(G_SW/2, cellHeight/2), "ac_bbw_rank_bkg"..(cellIdx < 4 and cellIdx or 4)..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
                local bgWidth,bgHeight = G_getW(cellBg), G_getH(cellBg)
                local flagSp = G_addSp(cellBg,ccp(headerLbPosXTb[1]-5,bgHeight/2),"ac_bbw_rank_bkg_decoration_new.png",{noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
                local rankStr = cfg.rank[1] == cfg.rank[2] and cfg.rank[1] or (cfg.rank[1].."-"..cfg.rank[2])
                G_addLb(cellBg, ccp(G_getPx(flagSp), bgHeight/2+5), rankStr, 24, {anchorCcp=ccp(0.5,0.5), childNum=1, isBold=true})
                local starSp = G_addSp(cellBg,ccp(headerLbPosXTb[2]-5,bgHeight/2+10),"narrow_star_1.png",{noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.65})
                local starStr = cfg.addStar >= 0 and "+"..cfg.addStar or cfg.addStar
                G_addLb(cellBg, ccp(G_getPx(starSp), G_getPy(starSp)-G_getH(starSp)*starSp:getScale()/2-2), starStr, 20, {anchorCcp=ccp(0.5,1), childNum=1, isBold=true})

                local rewardTb = FormatItem(cfg.r,nil,true)
                local rwdNum = #rewardTb
                local posXTb = G_getIconSequencePosx(2, 65, headerLbPosXTb[3]-5, rwdNum)
                for k, v in pairs(rewardTb) do
                    G_addItem(cellBg, self.layerNum, ccp(posXTb[k],bgHeight/2), 60, v, {callFun=checkTvScroll, touchNum=3, anchorCcp=ccp(0.5,0.5),isShowNum=true})
                end
            else
                local cfg = narrowBattleVoApi:getCfg("rewardList")[cellIdx]

                local cellBg = G_addSp(cell, ccp(G_SW/2, cellHeight/2), "narrow_kill_cell"..(cfg.killNums >= 3 and 2 or 1)..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
                G_addWrapLb(cellBg, ccp(G_getW(cellBg)/2,G_getH(cellBg)-22), getlocal("narrowBattle_killRwdTitle",{cfg.killNums}), G_getLS(22,18), 500, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

                local rewardTb = FormatItem(cfg.r,nil,true)
                local rwdNum = #rewardTb
                local posXTb = G_getIconSequencePosx(2, 100, G_getW(cellBg)/2, rwdNum)
                for k, v in pairs(rewardTb) do
                    G_addItem(cellBg, self.layerNum, ccp(posXTb[k],70), 90, v, {callFun=checkTvScroll, touchNum=3, anchorCcp=ccp(0.5,0.5),isShowNum=true})
                end
            end
    
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, tvHeight),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setPosition(0,10)
    tv:setMaxDisToBottomOrTop(50)
    layer:addChild(tv,10)
end

function narrowBattleInfoDialogTabReward:getGradeRewardCellNum()
    local cfg = narrowBattleVoApi:getCfg("groupRankList")[self.selectGradeIdx]
    return #cfg
end

function narrowBattleInfoDialogTabReward:getKillRewardCellNum()
    local cfg = narrowBattleVoApi:getCfg("rewardList")
    return SizeOfTable(cfg)
end

function narrowBattleInfoDialogTabReward:getPageLayer(grade)

    local bgWidth, bgHeight = G_SW, 300

    local layer = CCLayer:create()
    layer:setAnchorPoint(ccp(0,0))
    layer:setContentSize(CCSizeMake(bgWidth, bgHeight))

    local gradeSp = G_addSp(layer, ccp(bgWidth/2,bgHeight/2), narrowBattleVoApi:getGradePic(grade), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1,scale=0.85})

    local picIdx = narrowBattleVoApi:getGradeEffPicId(grade)
    G_addOneEff(layer, ccp(bgWidth/2, G_getPy(gradeSp)-60), 10, "narrow_eff_grade"..picIdx.."_", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), isblend=false, scale = 2, childNum=0})

    local gradeBgSp = G_addSp(layer, ccp(bgWidth/2,50), "narrow_main_lbBg1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    G_addWrapLb(gradeBgSp, getCenterPoint(gradeBgSp), narrowBattleVoApi:getGradeStr(grade), 26, 300, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})
    
    local curGrade = narrowBattleVoApi:getMyGrade()
    if grade == curGrade then
        G_addWrapLb(gradeBgSp, ccp(G_getW(gradeBgSp)/2,0), getlocal("ac_zjdz_lab5",{getlocal("ac_jtzdy_stageCur")}), 20, 500, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top", isBold=true, fColor=G_ColorBlack})
    end

    return layer
end

function narrowBattleInfoDialogTabReward:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil

    G_rp("public/acBbw/acBbwImages2021")
    G_rj("public/narrowBattle/narrow_bkg_4.jpg")
    G_rj("public/narrowBattle/narrow_bkg_5.jpg")
    G_rp("public/narrowBattle/narrowBattleImage4")
    G_rp("public/narrowBattle/narrowBattleImage_grade1")
    G_rp("public/narrowBattle/narrowBattleImage_grade2")
end
