-- 王者之争内核 奖励界面 第一页 军团胜负
kingBattleSeaRewardDialogTab1={}
function kingBattleSeaRewardDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function kingBattleSeaRewardDialogTab1:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTabLayer()
	return self.bgLayer
end

function kingBattleSeaRewardDialogTab1:initTabLayer()

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-30, G_SH-200-95/2), 3, "serverSeaWarTeam_rwdInfo",{childNum=10})

    local dataTb = kingBattleVoApi:getTaskData()
    local selfData, otherData = G_clone(dataTb[1]), G_clone(dataTb[2])
    if kingBattleVoApi:checkIsPrepare() == true then
        otherData[1] = 0
        otherData[3] = getlocal("world_war_landType_unknow")
    end
    local selectTabIdx = kingBattleVoApi:getBattleCurDay()
    if selectTabIdx <= 0 then
        selectTabIdx = 1
    end
    local tvLayerTb = {}
    local rewardList = kingBattleVoApi:getRewardList()
    local tabNum = #rewardList
    local bgHeight = self.bgLayer:getContentSize().height-200
    local fontSize = G_getLS(20,16)
    local posYDiff = 7
    for k,v in pairs(rewardList) do

        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width,bgHeight))
        layer:setAnchorPoint(ccp(0,0))
        layer:setPosition(-9999,0)
        layer:setVisible(false)
        self.bgLayer:addChild(layer)
        tvLayerTb[k] = layer

        if k == selectTabIdx then
            layer:setPositionX(0)
            layer:setVisible(true)
        end

        local topBg = G_addSp(layer, ccp(G_SW/2,bgHeight-15), "seaWar_resultBg3.png", {anchorCcp=ccp(0.5,1), childNum=1})
        local selfNameLb = G_addWrapLb(topBg, ccp(50,G_getH(topBg)-5), kingBattleVoApi:getAllianceNameStr(selfData,true), fontSize, 220,{anchorCcp=ccp(0,1),lbType="left",lbTypeV="top"})
        local scoreStr = k<tabNum and getlocal("serverSeaWarTeam_dayScore") or getlocal("serverSeaWarTeam_totalScore")
        local scoreFontLb = G_addWrapLb(topBg, ccp(G_getPx(selfNameLb),G_getH(topBg)/2), scoreStr, fontSize, G_getW(selfNameLb),{anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center"})
        G_addWrapLb(topBg, ccp(G_getPx(selfNameLb),5), kingBattleVoApi:getDayScore(1, k, true), fontSize, G_getW(selfNameLb),{anchorCcp=ccp(0,0),lbType="left",lbTypeV="bottom"})

        local otherNameLb = G_addWrapLb(topBg, ccp(G_getW(topBg)-50,G_getPy(selfNameLb)), kingBattleVoApi:getAllianceNameStr(otherData,true), fontSize, 220,{anchorCcp=ccp(1,1),lbType="left",lbTypeV="top"})
        G_addWrapLb(topBg, ccp(G_getW(topBg)-50,G_getPy(scoreFontLb)), scoreStr, fontSize, G_getW(otherNameLb),{anchorCcp=ccp(1,0.5),lbType="left",lbTypeV="center"})
        G_addWrapLb(topBg, ccp(G_getW(topBg)-50,5), kingBattleVoApi:getDayScore(2, k, true), fontSize, G_getW(otherNameLb),{anchorCcp=ccp(1,0),lbType="left",lbTypeV="bottom"})
    
        local rewardCfg = v
        local cellWidth = 115
        for kk=1,2,1 do
            local bg = G_addSp(layer, ccp(G_SW/2,G_getPy(topBg)-10-G_getH(topBg)), "seaWar_resultBg"..kk..".png", {anchorCcp=ccp(0.5,1), childNum=1})
            if kk == 2 then
                bg:setPositionY(bg:getPositionY()-G_getH(bg)-10)
            end
            local titleStr = k<tabNum and getlocal("serverSeaWarTeam_rwdTitle"..kk) or getlocal("serverSeaWarTeam_rwdTitle"..(kk+2))
            G_addWrapLb(bg, ccp(G_getW(bg)/2,G_getH(bg)-25), titleStr, G_getLS(24,20), 400,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center"})
                
            local rwdTb = FormatItem(kk == 1 and rewardCfg.winR or rewardCfg.loseR)
            local rwdNum = #rwdTb
            local len = cellWidth * rwdNum
            G_addRewardListTableView(bg,CCSizeMake(len,110),ccp((G_getW(bg)-len)/2,20),self.layerNum,rwdTb,{isShowFDJ=true,isShowNum=true,cellWidth=cellWidth})
        end

        G_addWrapLb(layer, ccp(G_SW/2,(bgHeight-510)/2+5), getlocal("serverSeaWarTeam_rwdNeedPrompt"..(k<tabNum and 1 or 2),{kingBattleVoApi:getDayScore(1, k),rewardCfg.pScoreLimit}), G_getLS(20,16), G_SW-100,{anchorCcp=ccp(0.5,0),lbType="center",lbTypeV="bottom"})
        G_addWrapLb(layer, ccp(G_SW/2,(bgHeight-510)/2-5), getlocal("serverSeaWarTeam_rwdEmailTime",{kingBattleVoApi:getCfg("rewardTime")}), G_getLS(20,16), G_SW-100,{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top",fColor=G_subTitleColor})
    end

    local smallTabTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        local tabIdx = tag-10
        for k,v in pairs(smallTabTb) do
            if v:getTag()==(tabIdx+10) then
                v:setEnabled(false)
                selectTabIdx=tabIdx
                if v.blackSp then
                    v.blackSp:setVisible(false)
                end
                if v.borderSp then
                    v.borderSp:setVisible(true)
                end
            else
                v:setEnabled(true)
                if v.blackSp then
                    v.blackSp:setVisible(true)
                end
                if v.borderSp then
                    v.borderSp:setVisible(false)
                end
            end
        end
        for k,v in pairs(tvLayerTb) do
            if k==tabIdx then
                v:setPositionX(0)
                v:setVisible(true)
            else
                v:setPositionX(-99999)
                v:setVisible(false)
            end
        end
    end

    local posXTb = G_getIconSequencePosx(2,(G_SW-20)/tabNum,G_SW/2,tabNum)
    local tabArray = CCArray:create()
    for k = 1, tabNum, 1 do
        local tabItem = CCMenuItemImage:create("seaWar_day_"..k..".png", "seaWar_day_"..k..".png","seaWar_day_"..k..".png")
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setPosition(posXTb[k],G_SH-180)
        tabItem:setTag(k+10)
        tabItem:setEnabled(k~=selectTabIdx)
        tabArray:addObject(tabItem)

        local blackSp = CCSprite:createWithSpriteFrameName("seaWar_day_black.png")
        blackSp:setPosition(getCenterPoint(tabItem))
        blackSp:setVisible(k~=selectTabIdx)
        tabItem:addChild(blackSp,2)

        local borderSp = CCSprite:createWithSpriteFrameName("seaWar_day_select.png")
        borderSp:setPosition(getCenterPoint(tabItem))
        borderSp:setVisible(k==selectTabIdx)
        tabItem:addChild(borderSp,2)

        G_addWrapLb(tabItem, ccp(G_getW(tabItem)-2,2), k<tabNum and getlocal("serverSeaWarTeam_rwdTab"..k) or getlocal("serverSeaWarTeam_rwdTab4"), k<tabNum and 32 or G_getLS(20,15), 50,{anchorCcp=ccp(1,0),lbType="right",lbTypeV="bottom",fColor=ccc3(230,212,170)})

        tabItem.blackSp = blackSp
        tabItem.borderSp = borderSp

        smallTabTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(tabMenu,1)
    
end


function kingBattleSeaRewardDialogTab1:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
