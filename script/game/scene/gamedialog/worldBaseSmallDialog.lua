worldBaseSmallDialog=smallDialog:new()

--param type: 面板类型, 1是自己, 2是玩家, 3是矿点  4是入侵军
--param data: 数据, 坐标 ID等
function worldBaseSmallDialog:new(type,data)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.dialogWidth=540
	self.dialogHeight=780

	self.type=type
	self.data=data
	self.showPlayerImg=true --如果是玩家，可以切换形象和海域界面

	--如果是自己的话, 就把坐标修正为playerVo的xy, 防止搬家之后由于数据没有刷新造成的bug
	if(self.type==1)then
		self.data.x=playerVoApi:getMapX()
		self.data.y=playerVoApi:getMapY()
	end
	self.data.x=tonumber(self.data.x)
	self.data.y=tonumber(self.data.y)

	self.groundList={}

	self.baseCanAttackFly = false
	G_ap("boatImage/worldMap/richMineAndLandForm2")
	G_ap("boatImage/worldMap/worldMapBtn")
	G_ap("public/player/playerPhotoChange2")
	G_ap("public/armyUniform/armyUniformImage")
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/richMineAndLandForm.plist")
	return nc
end

function worldBaseSmallDialog:init(layerNum)
    local flag,goldMineLv=goldMineVoApi:isGoldMine(self.data.id)
	self.isTouch=nil
	self.layerNum=layerNum
	local function nilFunc()
		PlayEffect(audioCfg.mouseClick)
        return self:close()
	end
	local dialogBg
	if self.type == 4 then
        dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("invader_info_bg.png",CCRect(210, 150, 1, 1),nilFunc)
	else
		dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266, 60, 1, 1),nilFunc)
	end

	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
	self.bgLayer:setContentSize(self.bgSize)
	self.dialogLayer:addChild(self.bgLayer,1)
	self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
	self.dialogLayer:setBSwallowsTouches(true)

	local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(self.bgSize.width-closeBtnItem:getContentSize().width-12,self.bgSize.height-closeBtnItem:getContentSize().height-10)
    dialogBg:addChild(self.closeBtn)
	
	local fontSize = G_getLS(25,22)
	local titleStr
	if(self.type==3)then
		titleStr=getlocal("resource_minerals")..getlocal("world_scene_info")
	elseif self.type == 4 then
		if self.data.name then
			titleStr = self.data.name
		else
			titleStr = getlocal("invader_enemyName")
		end
	else
		if(self.type==1)then
			titleStr = G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName())
		elseif(self.type==2)then
			titleStr = self.data.name
		end
	end
	local titleLb=GetTTFLabelWrap(titleStr,fontSize,CCSizeMake(260,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	if self.type == 4 then
		titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-32))
	else
		titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-titleLb:getContentSize().height/2-10))
	end
	dialogBg:addChild(titleLb,1)
	titleLb:setColor(G_ColorWhite)
    
    -- 起始x坐标
	local startPosX = 28
	local posY=dialogBg:getContentSize().height-60
	-- 头像图片
	local playerPic
	local photoBoxAdd
	--左上角的头像
	if self.type==3 and self.data.type~=nil then
		playerPic = CCSprite:createWithSpriteFrameName("world_island_"..self.data.type..".png")
	elseif self.data.pic then
		if self.type==1 then
			photoBoxAdd = playerVoApi:getPicOther()
			playerPic = playerVoApi:getPlayerPhotoSpGroup2(playerVoApi:getPic(),photoBoxAdd,nil,nil,playerVoApi:getUid())
		else
			photoBoxAdd = {self.data.bpic,self.data.apic}
			playerPic = playerVoApi:getPlayerPhotoSpGroup2(self.data.pic,photoBoxAdd,nil,nil)
		end
	elseif self.type==4 then
		playerPic = CCSprite:createWithSpriteFrameName("giftBox.png")
	end

	local ay=posY-10
	if self.type==1 or self.type==2 then
		ay=posY-5
	end
	local photoBg=G_addSp(dialogBg, ccp(startPosX,ay), "blueBg.png", {anchorCcp=ccp(0,1), opacity=0})
	local defBkg=G_addSp(photoBg, G_getC(photoBg), "player_photo_img2.png", {anchorCcp=ccp(0.5,0.5), scale=100/150})

	if self.type>2 or (photoBoxAdd and tostring(photoBoxAdd[1])~="nil") then
		defBkg:setOpacity(0)
	end
		
	playerPic:setAnchorPoint(ccp(0.5,0.5))
	if self.type==3 then
		if flag==true and goldMineLv>0 then
	      	local starAni=CCParticleSystemQuad:create("public/goldmine/jinkuang.plist")
	        starAni:setPosition(playerPic:getContentSize().width/2,playerPic:getContentSize().height/2-20)
	        starAni:setPositionType(kCCPositionTypeGrouped)
	        playerPic:addChild(starAni)

	        local starAni2=CCParticleSystemQuad:create("public/goldmine/jinkuang2.plist")
	        starAni2:setPosition(playerPic:getContentSize().width/2,playerPic:getContentSize().height/2-40)
	        starAni2:setPositionType(kCCPositionTypeGrouped)
	        playerPic:addChild(starAni2)
	    end
	end
	local pw=(self.type==3 and self.data.type~=nil) and 160 or 100
	playerPic:setScale(pw/G_getW(playerPic))
	playerPic:setPosition(G_getC(photoBg))
	photoBg:addChild(playerPic,1)

	if self.data.type == 6 then
		G_addSp_noPlist(dialogBg, "public/player/businessCard/player_card_title.png", ccp(self.dialogWidth*0.5, self.dialogHeight-50), {anchorCcp=ccp(0.5, 1), childNum=0})
	end

	-- 海域战争期间，是否可以被击飞
	if self.type==2 and allianceDomainVoApi:checkUserCanAttackFly(self.data.level,self.data.allianceName,self.data.x,self.data.y)==true then 
		self.baseCanAttackFly = true
	end

	-- --判断被保护
 --    if self.type == 2 and self.data.ptEndTime>=base.serverTime and self.baseCanAttackFly==false then
 --        local protectedLb = GetTTFLabel(getlocal("city_info_protected_state"),25)
 --        protectedLb:setAnchorPoint(ccp(0.5,1))
 --        protectedLb:setPosition(ccp(photoBg:getPositionX() + (photoBg:getContentSize().width * 0.9)/2,photoBg:getPositionY() - photoBg:getContentSize().height * 0.9 - 25))
 --        dialogBg:addChild(protectedLb)
 --        protectedLb:setColor(G_ColorRed)
 --    end

	fontSize = G_getLS(20,18)
	-- if self.type==3 then
	-- 	posY = posY-10
	-- end

	local oneRowHeight = self.type==3 and 45 or 35

	local fontPosX = startPosX + 130
    
	local isRich=false
    if self.type==4 then
    	local invaderInfo = invaderVoApi:getInvaderInfoForShow()
    	if invaderInfo and invaderInfo.level then
	    	-- 等级
			local levelLb = GetTTFLabel(G_LV()..invaderInfo.level,fontSize-2)
			levelLb:setAnchorPoint(ccp(0.5,1))
			levelLb:setPosition(ccp(photoBg:getContentSize().width/2,-4))
			photoBg:addChild(levelLb,1)
		end

		-- 入侵军
		local invaderLb = GetTTFLabel(getlocal("serverwar_server_name"),G_t5)
		invaderLb:setAnchorPoint(ccp(0,1))
		invaderLb:setPosition(ccp(fontPosX,posY))
		dialogBg:addChild(invaderLb)

		-- 坐标数值
		local serverLb=GetTTFLabel(invaderVoApi:getFromServerName(),G_t16)
		serverLb:setAnchorPoint(ccp(0,1))
		serverLb:setPosition(ccp(invaderLb:getPositionX()+invaderLb:getContentSize().width+8,posY))
		dialogBg:addChild(serverLb)

        posY = posY - oneRowHeight
		-- 难度
		local difficultLb = GetTTFLabel(getlocal("invader_difficult"),G_t5)
		difficultLb:setAnchorPoint(ccp(0,1))
		difficultLb:setPosition(ccp(fontPosX,posY))
		dialogBg:addChild(difficultLb)

		-- 难度值
		local diffValueLb=GetTTFLabel(tostring(self.data.level),G_t16)
		diffValueLb:setAnchorPoint(ccp(0,1))
		diffValueLb:setPosition(ccp(difficultLb:getPositionX()+difficultLb:getContentSize().width+8,posY))
		dialogBg:addChild(diffValueLb)

		posY = posY - oneRowHeight
		-- 血量
		local hpLb = GetTTFLabel(getlocal("tankBlood"),G_t5)
		hpLb:setAnchorPoint(ccp(0,1))
		hpLb:setPosition(ccp(fontPosX,posY))
		dialogBg:addChild(hpLb)

		-- 当前血量/总血量
		local hpValueLb=GetTTFLabel(FormatNumber(self.data.hp) .."/"..FormatNumber(self.data.maxHp),G_t16)
		hpValueLb:setAnchorPoint(ccp(0,1))
		hpValueLb:setPosition(ccp(hpLb:getPositionX()+hpLb:getContentSize().width+8,posY))
		dialogBg:addChild(hpValueLb)
	else
		-- 矿点的名称放在下面 
		if self.type==3 then
			local nameStr = getlocal("world_island_"..(self.data.type))
			local nameColor=G_ColorWhite
			if flag==true then
				nameStr = getlocal("bountiful")..nameStr
				nameColor=G_ColorYellowPro
			end
			local nameLb
			if nameStr then
	            nameLb = GetTTFLabel(nameStr,fontSize)
				nameLb:setAnchorPoint(ccp(0,1))
				nameLb:setPosition(ccp(fontPosX,posY))
				nameLb:setColor(nameColor)
				dialogBg:addChild(nameLb,1)
			end

			local function onShowDetail()
				if G_checkClickEnable()==false then
					do return end
				else
					base.setWaitTime=G_getCurDeviceMillTime()
				end
				require "luascript/script/game/scene/gamedialog/mineSmallDialog"
		        local richLv=self.data.richLv
		        local dataTb=worldBaseVoApi:getMineResContent(tonumber(self.data.type),tonumber(self.data.curLv),tonumber(richLv),tonumber(goldMineLv),false,nil,{pos=ccp(self.data.x,self.data.y)})
		        smallDialog:showMineInfoDialog("TankInforPanel.png",CCSizeMake(450,342),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),dataTb,nil,true,true,self.layerNum+1)
			end
			local detailItem=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",onShowDetail,2,nil,25)
			local detailBtn=CCMenu:createWithItem(detailItem)
			detailBtn:setPosition(ccp(self.dialogWidth-detailItem:getContentSize().width*0.5-15,posY-20))
			detailBtn:setTouchPriority(-(layerNum-1)*20-4)
			dialogBg:addChild(detailBtn)
		end

		-- 等级
		local level = 0
		if flag == true then
			level = goldMineLv
		elseif(self.type==1)then
	        level = playerVoApi:getPlayerLevel()
		else
			level = tonumber(self.data.curLv)
		end
		local levelLb = GetTTFLabel(G_LV()..level,fontSize-2)
		levelLb:setAnchorPoint(ccp(0.5,1))
		levelLb:setPosition(ccp(photoBg:getContentSize().width/2, self.type==3 and 0 or -4))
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
		local mineRichLv = 0
		-- 矿点资源信息
		if self.type==3 then

			-- 显示富矿加成
			if base.landFormOpen==1 and base.richMineOpen==1 then

				mineRichLv=self.data.richLv
				if((flag==true and goldMineLv>0) or mineRichLv>0)then
					local baseAdd=0
					local mineColor=G_ColorWhite
					if flag==true and goldMineLv>0 then
						baseAdd=goldMineVoApi:getGoldMineAdd()
						mineColor=G_ColorYellowPro
					elseif mineRichLv>0 then
						baseAdd=worldBaseVoApi:getRichMineAdd(mineRichLv)*100
						mineColor=worldBaseVoApi:getRichMineColorByLv(mineRichLv)
					end
					-- 坐标向下
					posY = posY - oneRowHeight+2
					local resIconName=worldBaseVoApi:getBaseResPicName(self.data.type)
					if(resIconName)then
						isRich=true
						local resIcon=CCSprite:createWithSpriteFrameName(resIconName)
						resIcon:setAnchorPoint(ccp(0,0.5))
						resIcon:setPosition(ccp(fontPosX,posY-resIcon:getContentSize().height/2))
						resIcon:setScale(1)
						dialogBg:addChild(resIcon)
						local resAddLb=GetTTFLabel("x"..baseAdd.."%",20)
						resAddLb:setAnchorPoint(ccp(0,1))
						resAddLb:setPosition(ccp(resIcon:getPositionX()+resIcon:getContentSize().width*1.6,posY))
						resAddLb:setColor(mineColor)
						dialogBg:addChild(resAddLb)
					end
				end
			end

			-- 显示富矿提示按钮
			if base.richMineOpen==1 then
				local function showInfo()
					if G_checkClickEnable()==false then
						do return end
					else
						base.setWaitTime=G_getCurDeviceMillTime()
					end
					PlayEffect(audioCfg.mouseClick)
		            local strSize=25
		            if G_getCurChoseLanguage()=="ru" then
		                strSize=22
		            end
					local tabStr={"\n",getlocal("richMine_info4"),"\n",getlocal("richMine_info3"),"\n",getlocal("richMine_info2"),"\n",getlocal("richMine_info1"),"\n"}
					local tabColor ={G_ColorYellowPro,G_ColorYellowPro,G_ColorYellowPro,G_ColorYellowPro,G_ColorYellowPro,G_ColorYellowPro,G_ColorYellowPro,G_ColorYellowPro,G_ColorYellowPro}
					local td=smallDialog:new()
					local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,strSize,tabColor)
					sceneGame:addChild(dialog,self.layerNum+1)
				end
				local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
				infoItem:setScale(0.8)
				infoItem:setAnchorPoint(ccp(0,1))
				local infoBtn = CCMenu:createWithItem(infoItem)
				infoBtn:setPosition(ccp(10, self.dialogHeight-55))
				infoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
				dialogBg:addChild(infoBtn,3)
			end


		-- 玩家基地信息
		else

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
			if self.data.allianceName and self.data.allianceName~="" then

				-- 坐标向下
				posY = posY - oneRowHeight

				-- 文字
				local powerFontLb = GetTTFLabel(getlocal("alliance_list_scene_name"),fontSize)
				powerFontLb:setAnchorPoint(ccp(0,1))
				powerFontLb:setPosition(ccp(fontPosX,posY))
				dialogBg:addChild(powerFontLb,1)

				-- 数值
				local powerLb = GetTTFLabel(self.data.allianceName,fontSize)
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
		end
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

	if self.type==3 and isRich==false then
		posY = posY - oneRowHeight
		-- 距离文字
		local disFontLb = GetTTFLabel(getlocal("near_search_distance"),fontSize)
		disFontLb:setAnchorPoint(ccp(0,1))
		disFontLb:setPosition(ccp(fontPosX,posY))
		dialogBg:addChild(disFontLb) 

		local playerX = tonumber(playerVoApi:getMapX())
		local playerY = tonumber(playerVoApi:getMapY())
		local point = CCPointMake(tonumber(self.data.x),tonumber(self.data.y))
		local distance = math.ceil(math.sqrt(math.pow(point.x-playerX,2)+math.pow(point.y-playerY,2)))
		-- 距离数值
		local disLb=GetTTFLabel(distance..getlocal("main_ui_direction_nautical_mile"),fontSize)
		disLb:setAnchorPoint(ccp(0,1))
		disLb:setColor(G_ColorYellowPro)
		disLb:setPosition(ccp(disFontLb:getPositionX()+disFontLb:getContentSize().width+8,posY))
		dialogBg:addChild(disLb)
	end

	posY = G_getH(dialogBg)-200
	local mBkg=G_addScale9Sp(dialogBg, ccp(G_getW(dialogBg)*0.5, posY), "new_content_black.png", CCRect(9, 9, 2, 2), CCSizeMake(524, 450), {anchorCcp=ccp(0.5,1), chilNum=0} )
    local mBkg2=G_addSp(mBkg, ccp(G_getW(mBkg)*0.5, G_getH(mBkg)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), getlocal("world_ground_tip1"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
    
    if self.type==1 or self.type==2 then
    	local playerBkg
		local selfUsingCard, cd_card = playerVoApi:getUsingCard() -- 名片

    	if self.playerImgBtn==nil then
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
		local function changeImg()
			if self.showPlayerImg==true then
				self.showPlayerImg=false
				self.playerImgBtn:initWithSpriteFrameName("newBtn_player.png")
				playerBkg:setAnchorPoint(ccp(0.5, 999))
    			playerBkg:setVisible(false)
			else
				self.showPlayerImg=true
				self.playerImgBtn:initWithSpriteFrameName("newBtn_seaImg.png")
				playerBkg:setAnchorPoint(ccp(0.5, 1))
    			playerBkg:setVisible(true)
			end
		end
		self.playerImgBtn=G_addSp(dialogBg, ccp(G_getW(dialogBg)-15-30, posY-8-30), "newBtn_seaImg.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=changeImg, childNum=6, scale=0.9, touchNum=4})
	end

	startPosX = startPosX + 5
	posY=posY-100

	-- 显示地形
	for i=1,9 do
		local groundX,groundY=self:getPositionByIndex(i)
		local gType=worldBaseVoApi:getGroundType(groundX,groundY)
		local function showGroundDetail()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			worldBaseVoApi:showGroundTypeDetail(self.layerNum+1,gType,groundX,groundY)
		end
		local groundBg
		if(i==5)then
			-- 黄色
			groundBg=LuaCCScale9Sprite:createWithSpriteFrameName("rank1ItemBg_new.png",CCRect(20,20,10,10),showGroundDetail)
		else
			-- 绿色
			groundBg=LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg_new.png",CCRect(20,20,10,10),showGroundDetail)
		end
		groundBg:setTouchPriority(-(self.layerNum-1)*20-3)
		groundBg:setContentSize(CCSizeMake(120,65))
		local tmpX=(i-1)%3*125+150
		local tmpY=posY-math.floor((i-1)/3)*70
		groundBg:setPosition(ccp(tmpX,tmpY))

		local groundIcon
		if(gType==nil)then
			groundIcon=CCSprite:createWithSpriteFrameName("world_ground_new0.png")
		else
			groundIcon=CCSprite:createWithSpriteFrameName("world_ground_new"..gType..".png")
		end
		groundIcon:setPosition(ccp(groundBg:getContentSize().width/2,groundBg:getContentSize().height/2))
		groundBg:addChild(groundIcon)

		self.groundList[i]=groundBg
		dialogBg:addChild(groundBg,2)
	end
	if(self.type~=1)then
		self:setArrow()
	end

	posY=posY-220
	local buffDesc
	if(self.type~=1)then
		buffDesc=getlocal("world_ground_buff_title")
	else
		buffDesc=getlocal("world_ground_buff_title_self")
	end
	local buffDescLb=GetTTFLabelWrap(buffDesc,22,CCSizeMake(dialogBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	buffDescLb:setAnchorPoint(ccp(0,0.5))
	buffDescLb:setPosition(ccp(10,posY))
	dialogBg:addChild(buffDescLb)

	posY=posY-45

	-- 地形效果展示
	local attackCfg=worldBaseVoApi:getAttackGroundCfg(self.data.x,self.data.y)
	for k,v in pairs(attackCfg.attType) do
		local buffLb=GetTTFLabel(getlocal("world_ground_effect_"..v),22)
		buffLb:setAnchorPoint(ccp(0,0.5))
		buffLb:setPosition(ccp(200,posY))
		dialogBg:addChild(buffLb,2)

		local buffValue=attackCfg.attValue[k].."%"
		if(attackCfg.attValue[k]>=0)then
			buffValue="+"..buffValue
		end
		local buffValueLb=GetTTFLabel(buffValue,22)
		if(attackCfg.attValue[k]>0)then
			buffValueLb:setColor(G_ColorEquipGreen)
		elseif(attackCfg.attValue[k]<0)then
			buffValueLb:setColor(G_ColorRed)
		end
		buffValueLb:setAnchorPoint(ccp(0,0.5))
		buffValueLb:setPosition(ccp(200+buffLb:getContentSize().width+15,posY))
		dialogBg:addChild(buffValueLb,2)
		posY=posY-40
	end

	posY=posY-40

	-- 点击阴影区域关闭面板
    local function touchBackSpFunc()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchBackSpFunc)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg,-1)

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))

	self:initBtn(dialogBg, fontSize, layerNum, posY)
	self:show()

	return self.dialogLayer
end

function worldBaseSmallDialog:initContent(playerBkg)
    local playerPic="armyUniform_image_".. armyUniformVoApi:getUserImageId(self.data.oid) .. ".png"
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

            local auId=armyUniformVo.medal
            if auId and tonumber(auId)~=-1 then
                -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages.plist")
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages2.plist")
                -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
                -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
                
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
                
                local id = armyUniformVoApi:getUserPlanEquipId(self.data.oid, k)
                local vo = armyUniformVoApi:getUserArmyUniformVo(self.data.oid,id)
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

function worldBaseSmallDialog:initBtn(dialogBg, fontSize, layerNum, posY)
	local cNum = 6
	-- if self.data.type == 6 then
	-- 	G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 20), "BlackBg.png", CCRect(2,2,2,2), CCSizeMake(self.dialogWidth-15, 110), {anchorCcp=ccp(0.5, 0),opacity=255, childNum=cNum})
	-- end
	fontSize=G_getLS(22,20)
	local btnY=50
	local btnTb={}
	-- 收藏按钮
	if(self.type~=1 and self.type~= 4)then
		local function onFavor()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			self:addToFavor()
		end
	    local btn=G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth-40, self.dialogHeight-180), "", "newBtn_getSave.png", "newBtn_getSave.png", onFavor, {anchorCcp=ccp(0.5,0), childNum=cNum+1, touchNum=5, lbTag=1136, scale=0.8})
	    -- table.insert(btnTb, btn)
	 --    local lb=tolua.cast(btn:getChildByTag(1136),"CCLabelTTF")
		-- G_addWrapLb(btn, ccp(self.dialogWidth-50,20), getlocal("world_scene_collect"), G_getLS(20,18), 100, {anchorCcp=ccp(0,1), lbType="center"})
	end

	-- 发送邮件按钮
	if self.type==2 then
		local function onSendMail()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			PlayEffect(audioCfg.mouseClick)
			self:sendMail()
		end
		local btn=G_addBtn(self.bgLayer, self.layerNum, ccp(0, btnY), getlocal("email_email"), "newBtn_sendEmail.png", "newBtn_sendEmail.png", onSendMail, {anchorCcp=ccp(0.5,0), childNum=cNum+1, touchNum=5, lbTag=1136})
	    table.insert(btnTb, btn)
	end

	-- 死斗按钮
	if self.type==2 and G_checkSwitchOpen("zjgx_s20Switch") == true then
		-- 战机革新“死斗”技能攻击入口
		if planeZjgxVoApi:isSkillTreeSystemOpen() == true then
			-- 死斗技能已经解锁
			local sid = "s20"
			local sinfo,maxLv=planeZjgxVoApi:getNewSkillInfoById(sid)
			if sinfo and sinfo.lv and sinfo.lv >= 1 then
				local function onDeathFight()
					if G_checkClickEnable()==false then
						do return end
					else
						base.setWaitTime=G_getCurDeviceMillTime()
					end
					PlayEffect(audioCfg.mouseClick)	
					self:deathFight()
				end
	
				local btnStr = planeZjgxVoApi:getNewSkillNameStr(sid)
				local btn=G_addBtn(self.bgLayer, self.layerNum, ccp(0, btnY), btnStr, "newBtn_siDou.png", "newBtn_siDou.png", onDeathFight, {anchorCcp=ccp(0.5,0), childNum=cNum+1, touchNum=5, lbTag=1136})
	    table.insert(btnTb, btn)
			end
		end
	end

	if self.type == 4 then
		-- 详情按钮
		local function onDetail()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			local invaderInfo = invaderVoApi:getInvaderInfoForShow()
			if invaderInfo then
				invaderInfo.name = self.data.name
				invaderVoApi:showEnemyInfoSmallDialog(layerNum+1,invaderInfo)
			end
		end
		local btn=G_addBtn(self.bgLayer, self.layerNum, ccp(G_getW(dialogBg)-35, G_getH(dialogBg)-90), "", "new_info_btn.png", "newBtn_att.png", onDetail, {anchorCcp=ccp(0.5,0.5), childNum=cNum+1, touchNum=5})

		-- 攻击按钮
		local function onClickRightBtn()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			self:attackInvader()
		end
		local btn=G_addBtn(self.bgLayer, self.layerNum, ccp(0, btnY), getlocal("city_info_attack"), "newBtn_att.png", "newBtn_att.png", onClickRightBtn, {anchorCcp=ccp(0.5,0), childNum=cNum+1, touchNum=5, lbTag=1136})
	    table.insert(btnTb, btn)
	elseif(self.type~=1)then

		-- 侦察按钮
		local function onScout()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			self:scout()
		end
		local btn=G_addBtn(self.bgLayer, self.layerNum, ccp(0, btnY), getlocal("city_info_scout"), "newBtn_lookAt.png", "newBtn_lookAt.png", onScout, {anchorCcp=ccp(0.5,0), childNum=cNum+1, touchNum=5, lbTag=1136})
	    table.insert(btnTb, btn)

		-- 攻击或驻防按钮
		local function onClickRightBtn()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			if self.data.allianceName and allianceVoApi:isSameAlliance(self.data.allianceName) then
				self:help()
			else
				self:attack()
			end
		end
		local rightStr
		local zcBtnPic=""
		if self.data.allianceName and allianceVoApi:isSameAlliance(self.data.allianceName) then
			rightStr=getlocal("city_info_doubleCover")
			zcBtnPic="newBtn_lookAt2.png"
		else
			rightStr=getlocal("city_info_attack")
			zcBtnPic="newBtn_att.png"
		end
		local btn=G_addBtn(self.bgLayer, self.layerNum, ccp(0, btnY), rightStr, zcBtnPic, zcBtnPic, onClickRightBtn, {anchorCcp=ccp(0.5,0), childNum=cNum+1, touchNum=5, lbTag=1136})
	    table.insert(btnTb, btn)

		if self.type~=3 then
			local itemNum = bagVoApi:getItemNumId(3305) or 0
			if itemNum and itemNum>0 then
				local function showSelectSmallDialog()
			        if G_checkClickEnable()==false then
			            do return end
			        else
			            base.setWaitTime=G_getCurDeviceMillTime()
			        end
			        PlayEffect(audioCfg.mouseClick)
			    	local function onConfirm( ... )
						local function mapRadarscanCallback()
				        	self:close()
				        end
				        local targetName=self.data.name or ""
					    bagVoApi:mapRadarscan("p3305",targetName,layerNum,mapRadarscanCallback)
			    	end
					smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,450),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("use_prop_confirm_desc"),nil,self.layerNum+1,nil,nil,nil,nil,nil,nil,nil,3305)
			    end
			    local btn=G_addBtn(self.bgLayer, self.layerNum, ccp(0, btnY), getlocal("search_fleet_btn"), "newBtn_zhuJun.png", "newBtn_zhuJun.png", showSelectSmallDialog, {anchorCcp=ccp(0.5,0), childNum=cNum+1, touchNum=5, lbTag=1136})
	    		table.insert(btnTb, btn)
			end
		end
	else
		-- 进入基地按钮
		local function onEnterBase()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			if base.allianceDomainSwitch==1 and allianceDomainVoApi:getSelectAllianceBaseFlag()==true then
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_select_area_prompt"),30)
				do return end
			end
			self:enterBase()
		end
		local btn=G_addBtn(self.bgLayer, self.layerNum, ccp(0, btnY), getlocal("island"), "newBtn_goHome.png", "newBtn_goHome.png", onEnterBase, {anchorCcp=ccp(0.5,0), childNum=cNum+1, touchNum=5, lbTag=1136})
	    		table.insert(btnTb, btn)

		if base.baseSkinSwitch2 == 1 then
            -- 进入基地皮肤装扮界面
			local function onEnterBaseSkin()
				if G_checkClickEnable()==false then
					do return end
				else
					base.setWaitTime=G_getCurDeviceMillTime()
				end
				baseSkinVoApi:showMainDialog(layerNum+1)
			end
			local btn=G_addBtn(self.bgLayer, self.layerNum, ccp(0, btnY), getlocal("baseSkin_title"), "newBtn_goSkin.png", "newBtn_goSkin.png", onEnterBaseSkin, {anchorCcp=ccp(0.5,0), childNum=cNum+1, touchNum=5, lbTag=1136})
	    	table.insert(btnTb, btn)
		end
	end

	local mw=#btnTb>4 and 100 or 120
	local btnX=G_getCenterSx(524,mw,#btnTb,0)
	for k,v in pairs(btnTb) do
		v:setPositionX(btnX+mw*(k-1))
		local lb=tolua.cast(v:getChildByTag(1136),"CCLabelTTF")
		lb:setVisible(false)
		G_addWrapLb(v, ccp((G_getW(v)-mw)*0.5,-12), lb:getString(), G_getLS(20,18), mw, {anchorCcp=ccp(0,0.5), lbType="center"})
		-- lb:setContentSize(CCSizeMake(100, G_getH(lb)));
	end
end

function worldBaseSmallDialog:getPositionByIndex(index)
	local groundX,groundY
	if(index==1)then
		groundX=self.data.x-1
		groundY=self.data.y-1
	elseif(index==2)then
		groundX=self.data.x
		groundY=self.data.y-1
	elseif(index==3)then
		groundX=self.data.x+1
		groundY=self.data.y-1
	elseif(index==4)then
		groundX=self.data.x-1
		groundY=self.data.y
	elseif(index==5)then
		groundX=self.data.x
		groundY=self.data.y
	elseif(index==6)then
		groundX=self.data.x+1
		groundY=self.data.y
	elseif(index==7)then
		groundX=self.data.x-1
		groundY=self.data.y+1
	elseif(index==8)then
		groundX=self.data.x
		groundY=self.data.y+1
	elseif(index==9)then
		groundX=self.data.x+1
		groundY=self.data.y+1
	end
	return groundX,groundY
end

function worldBaseSmallDialog:setArrow()
	local direction=worldBaseVoApi:getAttackDirection(self.data.x,self.data.y,playerVoApi:getMapX(),playerVoApi:getMapY())
	if(direction==nil)then
		do return end
	end
	local arrowSP=G_getDirectionSp(direction, true)
	local bgPosX,bgPosY=self.groundList[direction]:getPosition()
	local bgSize=self.groundList[direction]:getContentSize()
	local posX,posY
	if(direction==1)then
		posX=bgPosX+bgSize.width/2
		posY=bgPosY-bgSize.height/2
	elseif(direction==2)then
		posX=bgPosX
		posY=bgPosY-bgSize.height/2
	elseif(direction==3)then
		posX=bgPosX-bgSize.width/2
		posY=bgPosY-bgSize.height/2
	elseif(direction==4)then
		posX=bgPosX+bgSize.width/2
		posY=bgPosY
	elseif(direction==5)then
		posX=bgPosX
		posY=bgPosY
	elseif(direction==6)then
		posX=bgPosX-bgSize.width/2
		posY=bgPosY
	elseif(direction==7)then
		posX=bgPosX+bgSize.width/2
		posY=bgPosY+bgSize.height/2
	elseif(direction==8)then
		posX=bgPosX
		posY=bgPosY+bgSize.height/2
	elseif(direction==9)then
		posX=bgPosX-bgSize.width/2
		posY=bgPosY+bgSize.height/2
	end
	arrowSP:setPosition(ccp(posX,posY))
	self.bgLayer:addChild(arrowSP, 2)
end

--同军团协防
function worldBaseSmallDialog:help()
	--判断是否是盟友 同联盟
	if self.data.allianceName and allianceVoApi:isSameAlliance(self.data.allianceName) then
		--判断是否有能量
		if playerVoApi:getEnergy()<=0 then
			local function buyEnergy()
				G_buyEnergy(5)
			end
			smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyEnergy,getlocal("dialog_title_prompt"),getlocal("energyis0"),nil,4)
			do return end
		end
		self:realClose()
        require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
		local td=tankAttackDialog:new(self.data.type,self.data,4)
		local tbArr={getlocal("AEFFighting"),getlocal("dispatchCard"),getlocal("repair")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("fleetCover"),true,7)
		sceneGame:addChild(dialog,4)
	else
		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage5009"),true,4)
	end
end

function worldBaseSmallDialog:showPlayerDetail()
	require "luascript/script/game/scene/gamedialog/worldBaseSmallDetailDialog"
	local detailDialog=worldBaseSmallDetailDialog:new(self.data)
	detailDialog:init(self.layerNum+1)
end

--收藏
function worldBaseSmallDialog:addToFavor()
	self:realClose()
	local bookmarkTypeTab={0,0,0}
	local bookmarkType
	local function operateHandler(tag1,object)
		PlayEffect(audioCfg.mouseClick)
		local selectIndex=self.btnTab[tag1]:getSelectedIndex()
		if selectIndex==1 then
			bookmarkType=tag1
		else
			bookmarkType=0
		end
		bookmarkTypeTab[tag1]=bookmarkType
	end
	self.btnTab={}
	local tabBtn=CCMenu:create()
	for i=1,3 do
		local height=0
		local tabBtnItem
		if i==1 then
			local selectSp1 = CCSprite:createWithSpriteFrameName("ui2022_colletFlag_11.png")
			local selectSp2 = CCSprite:createWithSpriteFrameName("ui2022_colletFlag_11.png")
			local menuItemSp1 = CCMenuItemSprite:create(selectSp1,selectSp2)
			local selectSp3 = CCSprite:createWithSpriteFrameName("ui2022_colletFlag_12.png")
			local selectSp4 = CCSprite:createWithSpriteFrameName("ui2022_colletFlag_12.png")
			local menuItemSp2 = CCMenuItemSprite:create(selectSp3,selectSp4)
			tabBtnItem = CCMenuItemToggle:create(menuItemSp1)
			tabBtnItem:addSubItem(menuItemSp2)
			tabBtnItem:setPosition(0,height)
		elseif i==2 then

            local btnStr="ui2022_colletFlag_21.png"
            local btnDownStr="ui2022_colletFlag_22.png"
            if G_getBHVersion()==2 then
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/banhao_change.plist")
                btnStr="worldBtnEnemy_banhao.png"
                btnDownStr="worldBtnEnemy_Down_banhao.png"
            end
			local selectSp1 = CCSprite:createWithSpriteFrameName(btnStr)
			local selectSp2 = CCSprite:createWithSpriteFrameName(btnStr)
			local menuItemSp1 = CCMenuItemSprite:create(selectSp1,selectSp2)
			local selectSp3 = CCSprite:createWithSpriteFrameName(btnDownStr)
			local selectSp4 = CCSprite:createWithSpriteFrameName(btnDownStr)
			local menuItemSp2 = CCMenuItemSprite:create(selectSp3,selectSp4)
			tabBtnItem = CCMenuItemToggle:create(menuItemSp1)
			tabBtnItem:addSubItem(menuItemSp2)
			tabBtnItem:setPosition(160,height)
		elseif i==3 then
			local selectSp1 = CCSprite:createWithSpriteFrameName("ui2022_colletFlag_31.png")
			local selectSp2 = CCSprite:createWithSpriteFrameName("ui2022_colletFlag_31.png")
			local menuItemSp1 = CCMenuItemSprite:create(selectSp1,selectSp2)
			local selectSp3 = CCSprite:createWithSpriteFrameName("ui2022_colletFlag_32.png")
			local selectSp4 = CCSprite:createWithSpriteFrameName("ui2022_colletFlag_32.png")
			local menuItemSp2 = CCMenuItemSprite:create(selectSp3,selectSp4)
			tabBtnItem = CCMenuItemToggle:create(menuItemSp1)
			tabBtnItem:addSubItem(menuItemSp2)
			tabBtnItem:setPosition(320,height)
		end
		tabBtnItem:setAnchorPoint(CCPointMake(0,0))
		tabBtnItem:registerScriptTapHandler(operateHandler)
		tabBtnItem:setSelectedIndex(0)
		tabBtn:addChild(tabBtnItem)
		tabBtnItem:setTag(i)
		self.btnTab[i]=tabBtnItem
	end
	tabBtn:setPosition(ccp(70,20))
	local function saveHandler()
		local maxNum=bookmarkVoApi:getMaxNum()
		if bookmarkVoApi:getBookmarkNum(0)>=maxNum then
			smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("collect_border_max_num",{maxNum}),nil,4)
			do return end
		end
		if bookmarkVoApi:isBookmark(self.data.x,self.data.y) then
			smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("collect_border_same_book_mark",{self.data.x,self.data.y}),nil,4)
			do return end
		end
		local ifAddToNoTag=true
		local desc=G_getIslandName(self.data.type,self.data.name)..getlocal("city_info_level",{self.data.level})
		local function serverSuperMark(fn,data)
			base:checkServerData(data)
		end
		socketHelper:markBookmark(bookmarkTypeTab,desc,self.data.x,self.data.y,serverSuperMark)
		return true
	end
	local title=getlocal("collect_border_title")
	-- local content1=getlocal("collect_border_siteInfo")
	local nameStr=G_getIslandName(self.data.type,self.data.name)
	local content2=getlocal("collect_scene_loc",{self.data.x,self.data.y})
	local content3=getlocal("collect_border_type")
	local content={{nameStr,26},{content2,26},{content3,G_getLS(22,18)}}
	local rightStr=getlocal("collect_border_save")
	local itemTab={tabBtn}
	smallDialog:showPlayerInfoSmallDialog("PanelHeaderPopup.png",CCSizeMake(540,450),CCRect(0, 0, 400, 400),CCRect(168, 86, 10, 10),rightStr,saveHandler,nil,nil,title,content,nil,3,5,itemTab,nil,nil,self.data.pic)
end

--侦察
function worldBaseSmallDialog:scout()
	if self.data.oid==playerVoApi:getUid() then
		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("city_info_cant_scout_tip"),true,4)
		do return end
	end
	-- 不能侦查
	local canNotScout = self.data.ptEndTime>=base.serverTime 
	if allianceDomainVoApi:checkIsDomainWarStart()==true then
		-- 如果是小号，则看保护罩逻辑
		if self.data.level<=allianceDomainVoApi:getBaseLevelForAttackFly() then
		else
			if self.baseCanAttackFly==true then
				canNotScout = false
			end
		end
	end
	--判断被保护
	if canNotScout==true then
		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("playerhavenoFightBuffview"),true,4)
		do return end
	end
    require "luascript/script/config/gameconfig/island"
    local flag,goldMineLv=goldMineVoApi:isGoldMine(self.data.id)
	local level=self.data.curLv
	if flag==true and goldMineLv>0 then
		level=goldMineLv
	end

	-- 侦查所需要的稀土
  	local scoutRes=tonumber(islandCfg.scoutConsume[level]) or 0
  	local playerLevel = tonumber(playerVoApi:getPlayerLevel())
  	-- 玩家等级小于矿等级，则增加消耗的稀土
  	if  playerLevel<self.data.level then
        scoutRes = math.ceil(scoutRes*1.15^(self.data.level - playerLevel))
    end
	local function callBack()
	    if playerVoApi:getGold()>=scoutRes then
			local function mapScoutHandler(fn,data)
			    local cresult,retTb=base:checkServerData(data)
		        if cresult==true then
		        	if base.isCheckCode2 == 1 and retTb.data.captcha == true and retTb.data.question and retTb.data.captchaTs then
		        		local function sucCallBack(data)
		        			self:afterMapScout(data)
		        		end
		        		require "luascript/script/game/scene/gamedialog/checkCodeDialog"
		        		local target={x=self.data.x,y=self.data.y}
					    local sd=checkCodeDialog:new(target,retTb.data.question,tonumber(retTb.data.captchaTs),sucCallBack)
					    sd:init(self.layerNum+1)
					    do return end
					elseif base.isCheckCode2 == 1 and retTb.data.captcha == false and retTb.data.captchaTs then
						local cdTs = tonumber(retTb.data.captchaTs) - base.serverTime--失效剩余CD时间
						if cdTs < 0 then
							cdTs = 0
						end
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("checkCode2_inCDing",{G_getCountdownTimeStr(cdTs)}),30)
		        	    do return end
					end
		            self:afterMapScout(retTb.data.mail)	
			    end
			end

			local function realSendRequest()
	          -- body
	          local target={x=self.data.x,y=self.data.y}
	          socketHelper:mapScout(target,mapScoutHandler)
	        end

		    -- 验证码
		    local function sendRequest()
		        if base.isCheckCode==1 and base.isCheckCode2 == 0 then
			        local function checkcodeSuccess(fn,data)
		                local ret,sData = base:checkServerData(data)
		                realSendRequest()
			            if ret==true then
			                if sData and sData.data and sData.data.reward then
			                  local reward = FormatItem(sData.data.reward)
			                  G_showRewardTip(reward)
			                end
			            end
		            end
		            socketHelper:checkcodereward(checkcodeSuccess)
		        end   
		    end
	      
		    if G_isCheckCode()==true then
		        self:realClose()
		        smallDialog:initCheckCodeDialog(self.layerNum+1,sendRequest)
		    else
		        realSendRequest()
		    end
	    else
	      smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("reputation_scene_money_require"),true,4)
	    end
	end
    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("city_info_scout_tip",{scoutRes}),nil,4)
end


function worldBaseSmallDialog:afterMapScout(mailData)
	if base.isCheckCode==1 and base.isCheckCode2 == 0 then
        local checkcodeNum=CCUserDefault:sharedUserDefault():getIntegerForKey(G_checkCodeKey..playerVoApi:getUid())
        CCUserDefault:sharedUserDefault():setIntegerForKey(G_checkCodeKey..playerVoApi:getUid(),(checkcodeNum+1))
        CCUserDefault:sharedUserDefault():setIntegerForKey(G_lastMapscoutTime..playerVoApi:getUid(),base.serverTime)
    end

    local reportTb
    if mailData and mailData.report then
        reportTb=mailData.report
    end

    if(self.type==3 and base.richMineOpen==1)then
        local occupied=(self.data.oid and self.data.oid>0)
        local oldMineRichLv=self.data.richLv
        if(reportTb and reportTb[1] and reportTb[1].content and reportTb[1].content.info and reportTb[1].content.info.mapHeat)then
            local heatTime=tonumber(reportTb[1].content.info.mapHeat.ts)
            local heatPoint=tonumber(reportTb[1].content.info.mapHeat.point)
            if(heatTime and heatPoint)then
                local newMineRichLv=worldBaseVoApi:getRichMineLv(occupied,heatTime,heatPoint)
                if(newMineRichLv~=oldMineRichLv)then
                  eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=self.data.x,y=self.data.y}})
                end
            end
        end
    end
    self:realClose()
    

    if reportTb then
        local eid
        for k,v in pairs(reportTb) do
          eid=v.eid
        end
        if eid then
            require "luascript/script/game/scene/gamedialog/emailDetailDialog"
            local layerNum=4
            local td=emailDetailDialog:new(layerNum,2,eid)
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("scout_content_scout_title"),false,layerNum)
            sceneGame:addChild(dialog,layerNum)
        end
    end
end

function worldBaseSmallDialog:deathFight()
	local paramTb = {power=self.data.power}
	-- local beAttackedNum = 0 -- 对方已经被发起死斗的次数
	-- paramTb["beAttackedNum"]=beAttackedNum
	--判断被保护
	if self.data.ptEndTime>=base.serverTime and self.baseCanAttackFly==false then
		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("plane_skill_mailContent_attackFail2"),true,4)
		do return end
	end

	local function realAttack()
		self:realClose()
		-- 设置部队界面
		worldBaseVoApi:showAttackDialog(4,self.data.type,self.data,nil,nil,{isdeadfight=1})
	end

	--判断是否被占领
	if self.data.oid==playerVoApi:getUid() then
		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("city_info_cant_attack_tip"),true,4)
		do return end
	end

	--判断是否是盟友 同联盟
	if self.data.allianceName and allianceVoApi:isSameAlliance(self.data.allianceName) then
		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("city_info_cant_attack_tip_1"),true,4)
		do return end
	end
	--判断是否有能量
	if playerVoApi:getEnergy()<=0 then
		local function buyEnergy()
			G_buyEnergy(5)
		end
		smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyEnergy,getlocal("dialog_title_prompt"),getlocal("energyis0"),nil,4)
		do return end
	end

	-- 对方被死斗的次数已经达到上限了
	local beFightLimit = planeZjgxVoApi:getNewSkillCfg("protectLimit")
	if self.data.beDeathFightNum and self.data.beDeathFightNum >= beFightLimit then
		local tipStr = getlocal("plane_skill_mailContent_attackFail3")
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28)
		do return end
	end

	-- 其他的限制
	planeZjgxVoApi:checkCanDeathFight(true, 4, paramTb, realAttack)
end

--进攻
function worldBaseSmallDialog:attack()
	--判断是否被占领
	if self.data.oid==playerVoApi:getUid() then
		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("city_info_cant_attack_tip"),true,4)
		do return end
	end
	--判断被保护
	if self.data.ptEndTime>=base.serverTime and self.baseCanAttackFly==false then
		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("playerhavenoFightBuffattack"),true,4)
		do return end
	end
	--判断是否是盟友 同联盟
	if self.data.allianceName and allianceVoApi:isSameAlliance(self.data.allianceName) then
		smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("city_info_cant_attack_tip_1"),true,4)
		do return end
	end
	--判断是否有能量
	if playerVoApi:getEnergy()<=0 then
		local function buyEnergy()
			G_buyEnergy(5)
		end
		smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyEnergy,getlocal("dialog_title_prompt"),getlocal("energyis0"),nil,4)
		do return end
	end
	self:realClose()
	worldBaseVoApi:showAttackDialog(4,self.data.type,self.data)
end

--进攻
function worldBaseSmallDialog:attackInvader()
	--不消耗体力
	local openFlag = invaderVoApi:isOpen()
	if openFlag == 1 then
		if invaderVoApi:checkIfInBattle() == true then
			self:realClose()
			worldBaseVoApi:showAttackDialog(4,self.data.type,self.data)
		else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwarLocal_battleNotStart"),30)
		end
	elseif openFlag <= 0 then--0：开关未开
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("building_not_open"),30)
	elseif openFlag == 2 then--2：等级不够
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("invader_lvNotEnought",{invaderVoApi:getPermitLevel()}),30)
	end
end


--写邮件
function worldBaseSmallDialog:sendMail()
	if self.data.type~=6 then
		do return end
	end
	local target=self.data.name
	local lyNum=4
	self:realClose()
    require "luascript/script/game/scene/gamedialog/emailDetailDialog"
	local td=emailDetailDialog:new(lyNum,nil,nil,target)--这里没有传邮件的接受者iD，后端没返回
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("email_write"),false,lyNum)
	sceneGame:addChild(dialog,lyNum)
	PlayEffect(audioCfg.mouseClick)
end

--进入基地, 当该面板是点击自己的基地弹出来的时候使用
function worldBaseSmallDialog:enterBase()
	self:realClose()
	mainUI:changeToMyPort()
end

--因为要释放图片，所以重写realclose方法
function worldBaseSmallDialog:realClose()
	self.groundList=nil
	for k,v in pairs(G_SmallDialogDialogTb) do
	    if v==self then
	        v=nil
	        G_SmallDialogDialogTb[k]=nil
	    end
    end

	G_AllianceDialogTb["chatSmallDialog"]=nil
	base:removeFromNeedRefresh(self)
	if self.dialogLayer~=nil then
		self.dialogLayer:removeFromParentAndCleanup(true)
	end
	self.bgLayer=nil
	self.dialogLayer=nil
	self.bgSize=nil
	if self.refreshData~=nil then
		for k,v in pairs(self.refreshData) do
			self.refreshData[k]=nil
		end
	end
	self.refreshData=nil
	self.message=nil
	self.baseCanAttackFly = nil
	G_rp("boatImage/worldMap/richMineAndLandForm2")
	G_rp("boatImage/worldMap/worldMapBtn")
	G_rp("public/player/playerPhotoChange2")
	G_rp("public/armyUniform/armyUniformImage")
	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/worldMap/richMineAndLandForm.plist")
end
