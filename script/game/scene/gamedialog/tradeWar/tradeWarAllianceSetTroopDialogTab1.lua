-- 贸易战 设置军团护航部队 首页展示(实际tabIdx为4  1~3对应3支部队)
tradeWarAllianceSetTroopDialogTab1={}
function tradeWarAllianceSetTroopDialogTab1:new(tradeData)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.troopNodeTb = {}
    nc.tradeData = tradeData
    -- print("tradeWarAllianceSetTroopDialogTab1  tradeData === ")
    -- G_dayin(tradeData)
    G_ap("public/crossDrill/crossDrillImage1")
	return nc
end

function tradeWarAllianceSetTroopDialogTab1:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

    local topBgSp = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-G_is5x(150,140)), "crossDrill_vsBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=10})
    G_addSp(topBgSp, getCenterPoint(topBgSp), "crossDrill_3v3.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    self.startPosY = G_getPy(topBgSp) - G_getH(topBgSp) - G_is5x(20,5)

    local params = {}
    params.headWidth = 80
    params.posX = 10
    params.posY = G_getH(topBgSp)/2 + params.headWidth / 2
    params.parent = topBgSp
    params.pic = playerVoApi:getPic()
    local photoBoxTb = playerVoApi:getPicOther()
    params.border = photoBoxTb==nil and "" or photoBoxTb[1]
    params.add = photoBoxTb==nil and "" or photoBoxTb[2]
    G_addPhotoCommon(params)

    G_addWrapLb(topBgSp, ccp(105, params.posY), "S-"..base.curZoneID, G_getLS(19,16), 120,{anchorCcp=ccp(0,1),lbType="left",lbTypeV="top",childNum=1,fColor=G_subTitleColor})
    G_addWrapLb(topBgSp, ccp(105, params.posY-params.headWidth/2), playerVoApi:getPlayerName(), G_getLS(19,16), 120,{anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center",childNum=1})
    G_addWrapLb(topBgSp, ccp(105, params.posY-params.headWidth), getlocal("platWar_power",{FormatNumber(tonumber(playerVoApi:getPlayerPower()))}), G_getLS(19,16), 120,{anchorCcp=ccp(0,0),lbType="left",lbTypeV="bottom",childNum=1})

    local enemyData = {}
    if self.tradeData.trade and self.tradeData.trade.userList and self.tradeData.trade.userList[1] and self.tradeData.trade.userList[1][1] then
        enemyData = self.tradeData.trade.userList[1][1]
    end
    local params2 = {}
    params2.headWidth = params.headWidth
    params2.posX = G_getW(topBgSp) - 10 - params2.headWidth
    params2.posY = params.posY
    params2.parent = topBgSp
    params2.pic = enemyData[3] or 201
    params2.border = enemyData[4] or ""
    params2.add = enemyData[5] or ""
    G_addPhotoCommon(params2)

    G_addWrapLb(topBgSp, ccp(G_getW(topBgSp)-105, params2.posY), "S-"..self.tradeData.zid, G_getLS(19,16), 120, {anchorCcp=ccp(1,1),lbType="right",lbTypeV="top",childNum=1,fColor=G_subTitleColor})
    G_addWrapLb(topBgSp, ccp(G_getW(topBgSp)-105, params2.posY-params2.headWidth/2), enemyData[2] or "", G_getLS(19,16), 120,{anchorCcp=ccp(1,0.5),lbType="right",lbTypeV="center",childNum=1})
    G_addWrapLb(topBgSp, ccp(G_getW(topBgSp)-105, params2.posY-params2.headWidth), getlocal("platWar_power",{FormatNumber(enemyData[7] or 0)}), G_getLS(19,16), 120,{anchorCcp=ccp(1,0),lbType="right",lbTypeV="bottom",childNum=1})

    self:initTroopNode(1)
    self:initTroopNode(2)
    self:initTroopNode(3)

    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        for i = 1, 3, 1 do
            local fleetInfo = tankVoApi:getTanksTbByType(G_FIGHT_TYPE_tradeWar_aRob1+i-1)
            local flag = false
            if fleetInfo then
                for k, v in pairs(fleetInfo) do
                    if v and v[1] and v[2] and v[2] > 0 then
                        flag = true
                        break
                    end
                end
            end
            if flag == false then
                G_showTipsDialog(getlocal("tradeWar_robPrompt5",{getlocal("world_war_sub_title2"..(i+1))}))
                do return end
            end
        end

        tradeWarVoApi:showTradeMapDialog(self.layerNum+1,self.tradeData)
        self.parent:close()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW/2, self.startPosY - G_is5x(250,175)*3 - G_is5x(40,20)), getlocal("challenge"), "newUI_btn4.png","newUI_btn4.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,1), childNum=2, touchNum=6})

    local function refreshListener(event,data)
        if G_isNull(self.bgLayer) == false and data and data.troopIdx then
            self:initTroopNode(data.troopIdx)
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("tradeWar.aTradeSetRob.refresh",refreshListener)

	return self.bgLayer
end

function tradeWarAllianceSetTroopDialogTab1:initTroopNode(troopIdx)

    if G_isNull(self.bgLayer) == true then
        do return end
    end

    local node = self.troopNodeTb[troopIdx]

    if G_isNull(node) == false then
        node:removeFromParentAndCleanup(true)
        node = nil
    end

    node=CCNode:create()
    node:setAnchorPoint(ccp(0,0))
    node:setPosition(0,0)
    self.bgLayer:addChild(node, 2)
    self.troopNodeTb[troopIdx] = node

    local titleBgSp = G_addSp(node, ccp(G_SW/2,self.startPosY - G_is5x(250,175)*(troopIdx-1)), "newUI_titleBkg1.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
    G_addWrapLb(titleBgSp, getCenterPoint(titleBgSp), getlocal("world_war_battle_num_"..troopIdx), G_getLS(20,16), 190,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

    local cellBgPosY = G_getPy(titleBgSp) - G_getH(titleBgSp) - G_is5x(10,5)
    for cellIdx = 1, 2, 1 do
        local orderIdx = troopIdx
        local troopBg = CCSprite:createWithSpriteFrameName("crossDrill_myTroopBg.png")
        troopBg:setAnchorPoint(ccp(0.5,1))
        troopBg:setPosition(G_SW/2+(troopBg:getContentSize().width/2+10)*math.pow(-1,cellIdx),cellBgPosY)
        if cellIdx==2 then
            troopBg:setOpacity(0)
        end
        if G_is5x(1,2) == 2 then
            troopBg:setScale(0.7)
        end
        node:addChild(troopBg,1)

        local bgWidth = troopBg:getContentSize().width
        local bgHeight = troopBg:getContentSize().height

        if cellIdx == 1 then
            local IdxSp = CCSprite:createWithSpriteFrameName("crossDrill_index"..orderIdx..".png")
            IdxSp:setPosition(32,bgHeight-55)
            troopBg:addChild(IdxSp)
        end

        local fleetPosX = 70
        local fleetPosY = troopBg:getContentSize().height - G_is5x(15,5)
        local fleetInfo = nil
        if cellIdx == 1 then
            fleetInfo = tankVoApi:getTanksTbByType(G_FIGHT_TYPE_tradeWar_aRob1+troopIdx-1) or {}
        elseif cellIdx == 2 then
            fleetInfo = self.tradeData["tinfo"..troopIdx].fleetInfo or {}
        end
        local fleetWidth = 70
        for k = 1, 6, 1 do
            local v = fleetInfo[k]
            local fleetSp,fleetNumLb = nil, nil
            if v and v[1] and v[2] then
                fleetSp = tankVoApi:getFleetPicSp(v[1],nil,4)
                fleetNumLb = GetTTFLabelWrap(v[2],20,CCSizeMake(fleetWidth,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
            else
                fleetSp = CCSprite:createWithSpriteFrameName("crossDrill_empty.png")
            end
            fleetSp:setAnchorPoint(ccp(0,1))
            fleetSp:setPosition(fleetPosX+((k-1)%3)*(fleetWidth+7),fleetPosY)
            fleetSp:setScale(fleetWidth/fleetSp:getContentSize().width)
            troopBg:addChild(fleetSp,1)

            if fleetNumLb then
                fleetNumLb:setAnchorPoint(ccp(1,0))
                fleetNumLb:setPosition(fleetSp:getPositionX()+fleetSp:getContentSize().width*fleetSp:getScale()-5,fleetSp:getPositionY()-fleetSp:getContentSize().height*fleetSp:getScale()+2)
                troopBg:addChild(fleetNumLb,2)
            end

            if k == 3 then
                fleetPosY = fleetPosY - G_is5x(10,5) - fleetWidth
            end
        end
    end
    
end

function tradeWarAllianceSetTroopDialogTab1:dispose()

    eventDispatcher:removeEventListener("tradeWar.aTradeSetRob.refresh",self.refreshListener)

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil

    G_rp("public/crossDrill/crossDrillImage1")
end
