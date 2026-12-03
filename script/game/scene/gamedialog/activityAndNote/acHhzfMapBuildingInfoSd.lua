acHhzfMapBuildingInfoSd=smallDialog:new()

--param type: 面板类型, 1是自己, 2是玩家, 3是矿点 
--param data: 数据, 坐标 ID等
function acHhzfMapBuildingInfoSd:new(type)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.dialogWidth=540
	self.dialogHeight=668
	self.thisW=self.dialogWidth
	self.thisH=self.dialogHeight

	G_ap("public/player/playerPhotoChange2")
	G_ap("boatImage/worldMap/richMineAndLandForm2")
	G_ap("public/armyUniform/armyUniformImage")
	return nc
end

function acHhzfMapBuildingInfoSd:dispose()
	G_rp("public/player/playerPhotoChange2")
	G_rp("boatImage/worldMap/richMineAndLandForm2")
	G_rp("public/armyUniform/armyUniformImage")
end

function acHhzfMapBuildingInfoSd:init(layerNum, cellData, suitData)
	local vo = acHhzfVoApi:getAcVo()
	self.type = cellData.oid == playerVoApi:getUid() and 1 or 2
	self.data = cellData
	self.suitData = suitData

	self.isTouch=nil
	layerNum = layerNum + 1
	self.layerNum=layerNum
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(self.thisW, self.thisH)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

	-- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",touchLuaSpr,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width - 20,self.bgSize.height - 10))
    dialogBg:addChild(closeBtn)
	
	local fontSize = G_getLS(25,22)
	local titleStr = self.data.name
	local titleLb=GetTTFLabelWrap(titleStr,fontSize,CCSizeMake(260,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-titleLb:getContentSize().height/2-10))
	dialogBg:addChild(titleLb,1)
	titleLb:setColor(G_ColorWhite)
    
    -- 起始x坐标
	local startPosX = 28
	local posY=dialogBg:getContentSize().height-60
	-- 头像图片
	local playerPic = playerVoApi:getPlayerPhotoSpGroup2(self.data.pic,{self.data.bpic,self.data.apic},nil,nil)
	local ay=posY-5
	local photoBg=G_addSp(dialogBg, ccp(startPosX,ay), "blueBg.png", {anchorCcp=ccp(0,1), opacity=0})
	local defBkg=G_addSp(photoBg, G_getC(photoBg), "player_photo_img2.png", {anchorCcp=ccp(0.5,0.5), scale=100/150})
		
	playerPic:setAnchorPoint(ccp(0.5,0.5))
	local pw=100
	playerPic:setScale(pw/G_getW(playerPic))
	playerPic:setPosition(G_getC(photoBg))
	photoBg:addChild(playerPic,1)

	G_addSp_noPlist(dialogBg, "public/player/businessCard/player_card_title.png", ccp(self.dialogWidth*0.5, self.dialogHeight-50), {anchorCcp=ccp(0.5, 1), childNum=0})

	fontSize = G_getLS(20,18)

	local oneRowHeight = 35

	local fontPosX = startPosX + 130
    

	-- 等级
	local level = tonumber(self.data.level)
	local levelLb = GetTTFLabel(G_LV()..level,fontSize-2)
	levelLb:setAnchorPoint(ccp(0.5,1))
	levelLb:setPosition(ccp(photoBg:getContentSize().width/2, -4))
	photoBg:addChild(levelLb,1)
	if flag == true then
		levelLb:setColor(G_ColorYellowPro)
	end

	-- 军衔
	if self.data.rank then
		local rank = tonumber(self.data.rank)
		if rank>0 then

			local rankLbPosX = fontPosX
			if G_getCurChoseLanguage()=="cn" or G_getCurChoseLanguage()=="tw" then
				-- 军衔文字
				local rankFontLb = GetTTFLabel(getlocal("help2_t1_t3"),fontSize)
				rankFontLb:setAnchorPoint(ccp(0,1))
				rankFontLb:setPosition(ccp(fontPosX,posY))
				dialogBg:addChild(rankFontLb,1)
				rankLbPosX = rankFontLb:getPositionX()+rankFontLb:getContentSize().width+8
			end

			-- 军衔
			local rankLb = GetTTFLabel(playerVoApi:getRankName(rank),fontSize)
			rankLb:setAnchorPoint(ccp(0,1))
			rankLb:setPosition(ccp(rankLbPosX,posY))
			rankLb:setColor(G_ColorYellowPro)
			dialogBg:addChild(rankLb)

		    local rankSP = CCSprite:createWithSpriteFrameName(playerVoApi:getRankIconName(rank))
		    rankSP:setAnchorPoint(ccp(0,0.5))
		    rankSP:setScale(0.45)
		    rankSP:setPosition(ccp(rankLb:getPositionX()+rankLb:getContentSize().width+4,posY-13))
		    dialogBg:addChild(rankSP,1)
		end
	end
	
	-- 战斗力
	if self.data.power then

		-- 坐标向下
		posY = posY - oneRowHeight

		-- 文字
		local powerFontLb = GetTTFLabel(getlocal("showAttackRank"),fontSize)
		powerFontLb:setAnchorPoint(ccp(0,1))
		powerFontLb:setPosition(ccp(fontPosX,posY))
		dialogBg:addChild(powerFontLb,1)

		-- 数值
		local powerLb = GetTTFLabel(FormatNumber(self.data.power),fontSize)
		powerLb:setAnchorPoint(ccp(0,1))
		powerLb:setColor(G_ColorYellowPro)
		powerLb:setPosition(ccp(powerFontLb:getPositionX()+powerFontLb:getContentSize().width+8,posY))
		dialogBg:addChild(powerLb,1)
	end

	-- 军团
	if self.data.alliance and self.data.alliance~="" then

		-- 坐标向下
		posY = posY - oneRowHeight

		-- 文字
		local powerFontLb = GetTTFLabel(getlocal("alliance_list_scene_name"),fontSize)
		powerFontLb:setAnchorPoint(ccp(0,1))
		powerFontLb:setPosition(ccp(fontPosX,posY))
		dialogBg:addChild(powerFontLb,1)

		-- 数值
		local powerLb = GetTTFLabel(self.data.alliance,fontSize)
		powerLb:setAnchorPoint(ccp(0,1))
		powerLb:setColor(G_ColorYellowPro)
		powerLb:setPosition(ccp(powerFontLb:getPositionX()+powerFontLb:getContentSize().width+8,posY))
		dialogBg:addChild(powerLb,1)

	else

		-- 坐标向下
		posY = posY - oneRowHeight

		-- 文字
		local powerFontLb = GetTTFLabel(getlocal("alliance_list_scene_name"),fontSize)
		powerFontLb:setAnchorPoint(ccp(0,1))
		powerFontLb:setPosition(ccp(fontPosX,posY))
		dialogBg:addChild(powerFontLb,1)

		-- 数值
		local powerLb = GetTTFLabel(getlocal("alliance_info_content"),fontSize)
		powerLb:setAnchorPoint(ccp(0,1))
		powerLb:setColor(G_ColorYellowPro)
		powerLb:setPosition(ccp(powerFontLb:getPositionX()+powerFontLb:getContentSize().width+8,posY))
		dialogBg:addChild(powerLb,1)

	end

	posY = posY - oneRowHeight
	-- 坐标文字
	local posFontLb = GetTTFLabel(getlocal("city_info_coordinate"),fontSize)
	posFontLb:setAnchorPoint(ccp(0,1))
	posFontLb:setPosition(ccp(fontPosX,posY))
	dialogBg:addChild(posFontLb)

	-- 坐标数值
	local posLb=GetTTFLabel(getlocal("city_info_coordinate_style",{self.data.x,self.data.y}),fontSize)
	posLb:setAnchorPoint(ccp(0,1))
	posLb:setColor(G_ColorYellowPro)
	posLb:setPosition(ccp(posFontLb:getPositionX()+posFontLb:getContentSize().width+8,posY))
	dialogBg:addChild(posLb)

	posY = G_getH(dialogBg)-200
	local mBkg=G_addScale9Sp(dialogBg, ccp(G_getW(dialogBg)*0.5, posY), "new_content_black.png", CCRect(9, 9, 2, 2), CCSizeMake(524, 450), {anchorCcp=ccp(0.5,1), chilNum=0} )
    local mBkg2=G_addSp(mBkg, ccp(G_getW(mBkg)*0.5, G_getH(mBkg)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("world_ground_tip1"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
    
    local playerBkg
	local selfUsingCard, cd_card = playerVoApi:getUsingCard() -- 名片

	if self.type == 2 and self.data.userCard and self.data.userCard[1] and self.data.userCard[2] and base.serverTime < self.data.userCard[2] then -- 别的玩家
			-- 玩家名片
		playerBkg = playerVoApi:addCardSp(dialogBg, self.data.userCard[1], self.data.userCard[2], {pos=ccp(G_getW(dialogBg)*0.5, posY), anchorPoint=ccp(0.5, 1),childNum=5, layerNum=self.layerNum, callFun=function()end, touchNum=4})
	elseif self.type == 1 and selfUsingCard and selfUsingCard ~= "" and (cd_card == 0 or cd_card > 0 and base.serverTime < cd_card) then
		playerBkg = playerVoApi:addCardSp(dialogBg, selfUsingCard, cd_card, {pos=ccp(G_getW(dialogBg)*0.5, posY), anchorPoint=ccp(0.5, 1),childNum=5, layerNum=self.layerNum, callFun=function()end, touchNum=4})
	else
		playerBkg=G_addSp(dialogBg, ccp(G_getW(dialogBg)*0.5, posY), "worldMapInfoBkg.png", {anchorCcp=ccp(0.5,1), childNum=5, layerNum=self.layerNum, callFun=function()end, touchNum=4})
	end
	self:initContent(playerBkg)

end

function acHhzfMapBuildingInfoSd:initContent(playerBkg)
	local imageId = self.suitData.imageId
	local medal = self.suitData.medal
	local suit = self.suitData.suit
	local arinfo = self.suitData.arinfo
	local list = {}
    if arinfo then
        for k, v in pairs(arinfo) do
            local vo = armyUniformVo:new()
            vo:initWithData(k, v)
            list[k] = vo
        end
    end

    if imageId==nil or imageId==0 or imageId=="0" then
    	imageId = "i1"
    end
    local playerPic="armyUniform_image_".. imageId .. ".png"
    local playerImg=G_addSp2(playerBkg, ccp(G_getW(playerBkg)*0.5, G_getH(playerBkg)*0.5), playerPic, {anchorCcp=ccp(0.5,0.5), childNum=1})
    local scale=math.min(G_getW(playerBkg)/G_getW(playerImg), G_getH(playerBkg)/G_getH(playerImg))
    playerImg:setScale(scale)

    local armyUniformVo = armyUniformVoApi:getUserArmyUniformData(self.data.oid)
    
    local bgWidth = G_getW(playerBkg)
    local bgHeight = G_getH(playerBkg)
    
    local tvPosY = 0
    local tvHeight = bgHeight
    
    local sPosY = tvHeight-60
    local yDiff = 100
    
    local equipBgPos = {
        {60, sPosY - yDiff * 1}, -- 帽子
        {60, sPosY - yDiff * 2}, -- 衣服
        {60, sPosY - yDiff * 3}, -- 鞋子
        {bgWidth - 60, sPosY - yDiff * 1}, -- 对讲机
        {bgWidth - 60, sPosY - yDiff * 2}, -- 匕首
        {bgWidth - 60, sPosY - yDiff * 3}, -- 手枪
        {bgWidth / 2, sPosY - yDiff * 3 - 45}, -- 步枪
        {60, sPosY}, -- 饰品
    }
    
    local function tvCallBack(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            return 1
        elseif fn == "tableCellSizeForIndex" then
            return CCSizeMake(bgWidth, tvHeight)
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            
            local bgScale = 0.67
            
            -- 徽章底框
            local medalBgSp = CCSprite:createWithSpriteFrameName("aum_posBg3.png")
            medalBgSp:setAnchorPoint(ccp(0.5, 0.5))
            medalBgSp:setPosition(equipBgPos[8][1], equipBgPos[8][2])
            medalBgSp:setScale(bgScale)
            cell:addChild(medalBgSp)

            local auId=medal
            if auId and tonumber(auId)~=-1 then
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages.plist")
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages2.plist")
                
                local pic=achievementSelectVoApi:getIcon(auId)
                local medalSp = CCSprite:createWithSpriteFrameName(pic)
                medalSp:setPosition(getCenterPoint(medalBgSp))
                medalBgSp:addChild(medalSp)
                medalSp:setScale(0.8)

                achievementSelectVoApi:addEffSp(medalSp, auId)
            end
            
            for k = 1, armyUniformVoApi:getConfig("equipNums") do
                
                local bgPic = "aum_posBg" .. (k < 7 and 1 or 2) .. ".png"
                
                local equipBgSp = CCSprite:createWithSpriteFrameName(bgPic)
                equipBgSp:setAnchorPoint(ccp(0.5, 0.5))
                equipBgSp:setPosition(equipBgPos[k][1], equipBgPos[k][2])
                equipBgSp:setTag(k)
                equipBgSp:setScale(bgScale)
                cell:addChild(equipBgSp)
                
                local vo = nil
			    if suit and suit[k] ~= 0 then
			        id = suit[k]
			        vo = list[ suit[k] ]
			    end
                if vo then
                    local iconSp, iconBgTmp = armyUniformVoApi:getIconSp(vo, {bg = 1, parent = self, showType = 3, noLock = 1})
                    iconSp:setPosition(getCenterPoint(equipBgSp))
                    equipBgSp:addChild(iconSp, 1)
                else
                    local iconSp = CCSprite:createWithSpriteFrameName("aum_posIcon_"..k..".png")
                    iconSp:setPosition(getCenterPoint(equipBgSp))
                    equipBgSp:addChild(iconSp, 1)
                end
            end
            
            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    local armyUniformTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(bgWidth - 3, tvHeight), nil)
    armyUniformTv:setPosition(0, 0)
    armyUniformTv:setMaxDisToBottomOrTop(0)
    playerBkg:addChild(armyUniformTv, 1)
end


