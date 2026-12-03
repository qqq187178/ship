worldBaseSmallDialognew=smallDialog:new()

--param type: 面板类型, 1是自己, 2是玩家, 3是矿点  4是入侵军
--param data: 数据, 坐标 ID等
function worldBaseSmallDialognew:new(type,data)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.dialogWidth=508
	self.dialogHeight=555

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
	G_ap("public/newNearSearchImage")
	G_ap("boatImage/worldMap/worldMapBtn")
	G_ap("boatImage/worldMap/richMineAndLandForm2")
	G_ap("boatImage/worldMap/worldMapBtn")
	G_ap("public/player/playerPhotoChange2")
	G_ap("public/armyUniform/armyUniformImage")
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/richMineAndLandForm.plist")
	return nc
end

function worldBaseSmallDialognew:init(layerNum)
    local flag,goldMineLv=goldMineVoApi:isGoldMine(self.data.id)
	self.isTouch=nil
	self.layerNum=layerNum
	local function nilFunc()
		PlayEffect(audioCfg.mouseClick)
        return
	end
	local dialogBg
	dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("nnsImage_bg5.png",CCRect(266, 60, 1, 1),nilFunc)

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
	
	local fontSize = G_getLS(25,20)
	local titleStr,nameColor
	titleStr = getlocal("world_island_"..(self.data.type))
	nameColor=G_ColorWhite
	if flag==true then
		titleStr = getlocal("bountiful")..titleStr
		nameColor=G_ColorYellowPro
	end
	local titleLb=GetTTFLabelWrap(titleStr,fontSize,CCSizeMake(160,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
	titleLb:setAnchorPoint(ccp(1,0.5))
	titleLb:setPosition(ccp(self.dialogWidth-40,self.dialogHeight-32))
	dialogBg:addChild(titleLb,1)
	titleLb:setColor(nameColor)
    
    -- 起始x坐标
	local startPosX = 28
	local posY=dialogBg:getContentSize().height-60
	-- 头像图片
	local playerPic
	local photoBoxAdd
	--左上角的头像 1-2 2-5 3-4 4-3 5-6
	local typeToPicTb = {[1]=2,[2]=5,[3]=4,[4]=3,[5]=6,[6]=8}
	playerPic = CCSprite:createWithSpriteFrameName("nnsTabIcon_i"..typeToPicTb[self.data.type]..".png")
	playerPic:setAnchorPoint(ccp(0.5,0.5))
    playerPic:setPosition(130,self.dialogHeight-70)
	dialogBg:addChild(playerPic,1)

	-- 等级
	local level = 0
	if flag == true then
		level = goldMineLv
	else
		level = tonumber(self.data.curLv)
	end
	fontSize = G_getLS(20,18)
	local levelLb = GetTTFLabel(G_LV()..level,fontSize)
	levelLb:setAnchorPoint(ccp(1,0.5))
	levelLb:setPosition(ccp(self.dialogWidth-30,self.dialogHeight-120))
	dialogBg:addChild(levelLb,1)
	local levelLb2 = GetTTFLabel(getlocal("RankScene_level"),fontSize)
	levelLb2:setAnchorPoint(ccp(1,0.5))
	levelLb2:setPosition(ccp(self.dialogWidth-125,self.dialogHeight-120))
	dialogBg:addChild(levelLb2,1)
	if flag == true then
		levelLb:setColor(G_ColorYellowPro)
	end

	-- 坐标文字
	local posFontLb = GetTTFLabel(getlocal("city_info_coordinate"),fontSize)
	posFontLb:setAnchorPoint(ccp(1,0.5))
	posFontLb:setPosition(ccp(self.dialogWidth-125,self.dialogHeight-90))
	dialogBg:addChild(posFontLb)
	-- 坐标数值
	local posLb=GetTTFLabel(getlocal("city_info_coordinate_style",{self.data.x,self.data.y}),fontSize)
	posLb:setAnchorPoint(ccp(1,0.5))
	posLb:setPosition(ccp(self.dialogWidth-30,self.dialogHeight-90))
	dialogBg:addChild(posLb)


	local oneRowHeight = self.type==3 and 45 or 35

	local fontPosX = startPosX + 130
    
	local groundType = worldBaseVoApi:getGroundType(self.data.x,self.data.y)
    local function showSeaHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- worldBaseVoApi:showGroundTypeDetail(self.layerNum+1,groundType,self.data.x,self.data.y)
		self:showLandType()
    end

    local seaBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),showSeaHandler)
    seaBgSp:setContentSize(CCSize(90,75))
    seaBgSp:setAnchorPoint(ccp(0.5,0.5))
    seaBgSp:setPosition(self.dialogWidth-60,self.dialogHeight-180)
    seaBgSp:setTouchPriority(-(self.layerNum-1)*20-7)
    seaBgSp:setOpacity(0)
    dialogBg:addChild(seaBgSp)

    local seaInfoSp = CCSprite:createWithSpriteFrameName("nns_world_ground_"..groundType..".png")
    seaInfoSp:setAnchorPoint(ccp(0.5,0.5))
    seaInfoSp:setPosition(seaBgSp:getContentSize().width/2,seaBgSp:getContentSize().height/2)
    seaInfoSp:setScale(1)
    seaBgSp:addChild(seaInfoSp)

	local str=getlocal("goldmine_pro3")
	local descLb=GetTTFLabelWrap(str,G_getLS(20,18),CCSizeMake(dialogBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	descLb:setAnchorPoint(ccp(0.5,0.5))
	descLb:setPosition(ccp(dialogBg:getContentSize().width/2,75))
	descLb:setColor(G_ColorRed)
	dialogBg:addChild(descLb)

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
		local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo)
		infoItem:setAnchorPoint(ccp(1,0.5))
		infoItem:setPosition(55,self.dialogHeight-180)

		local btnMenu = CCMenu:createWithItem(infoItem)
		btnMenu:setTouchPriority(-(layerNum-1)*20-7)
		btnMenu:setPosition(ccp(0,0))
		dialogBg:addChild(btnMenu)
	end

	local dataTb=worldBaseVoApi:getMineResContent(tonumber(self.data.type),tonumber(self.data.curLv),tonumber(self.data.richLv),tonumber(goldMineLv),false,nil,{pos=ccp(self.data.x,self.data.y)})
	local function initResInfo(parent,pos,data)
		local itemPic = data.pic
		if data.type == "u" then
			if(data.key=="r1")then
				itemPic="newUI_resIcon_metal.png"
			elseif(data.key=="r2")then
				itemPic="newUI_resIcon_oil.png"
			elseif(data.key=="r3")then
				itemPic="newUI_resIcon_silicon.png"
			elseif(data.key=="r4")then
				itemPic="newUI_resIcon_uranium.png"
			elseif(data.key=="gold")then
				itemPic="newUI_resIcon_gold.png"
			end
		elseif data.type == "r" then
			itemPic="alien_tech_res_"..(RemoveFirstChar(data.key))..".png"
		end
		G_addSp(parent, pos, itemPic, {anchorCcp=ccp(0.5,0.5)})

        local numStr = FormatNumber(data.speed).."/h"
        if data.type and data.type == "uniformTech" then
            numStr = math.ceil(data.speed).."/h"
        end
        local resCountLb=GetTTFLabel(numStr,G_getLS(20,18))
        resCountLb:setAnchorPoint(ccp(0.5,0.5))
        resCountLb:setPosition(ccpAdd(pos,ccp(0,-80)))
        parent:addChild(resCountLb)
	end
	if SizeOfTable(dataTb) < 2 then
		local r1titleBg = G_addSp(dialogBg, ccp(self.dialogWidth/2, self.dialogHeight-225), "nnsImage_rewardbg3.png", {anchorCcp=ccp(0.5,0.5)})
		G_addLb(r1titleBg, getCenterPoint(r1titleBg), getlocal("mine_base_output"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3})
		initResInfo(dialogBg,ccp(self.dialogWidth/2, self.dialogHeight-290),dataTb[1])
	else
		local r1titleBg = G_addSp(dialogBg, ccp(75, self.dialogHeight-225), "nnsImage_rewardbg3.png", {anchorCcp=ccp(0.5,0.5)})
		G_addLb(r1titleBg, getCenterPoint(r1titleBg), getlocal("mine_base_output"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3})
		initResInfo(dialogBg,ccp(75, self.dialogHeight-290),dataTb[1])

		G_addSp(dialogBg, ccp(150, self.dialogHeight-290), "nnsImage_line.png", {anchorCcp=ccp(0.5,0.5)})

		local r2titleBg = G_addSp(dialogBg, ccp(317, self.dialogHeight-225), "nnsImage_rewardbg4.png", {anchorCcp=ccp(0.5,0.5)})
		G_addLb(r2titleBg, getCenterPoint(r2titleBg), getlocal("mine_special_output"), G_getLS(20,18), {fColor=ccc3(255,216,151),anchorCcp=ccp(0.5,0.5), childNum=3})

		local cellWidth,cellHeight = 100,200
		local cellNum = SizeOfTable(dataTb) - 1
		local listTv
		local function showStoneTvCallBack(handler,fn,idx,cel)
			if fn=="numberOfCellsInTableView" then
				return cellNum
			elseif fn=="tableCellSizeForIndex" then
				return CCSizeMake(cellWidth,cellHeight)
			elseif fn=="tableCellAtIndex" then
				local cell=CCTableViewCell:new()
				cell:autorelease()
	
				initResInfo(cell,ccp(cellWidth/2, cellHeight/2),dataTb[idx+2])
	
				return cell
			elseif fn=="ccTouchBegan" then
				return true
			elseif fn=="ccTouchMoved" then
			elseif fn=="ccTouchEnded"  then
			end
		end
		local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
		listTv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(320,cellHeight),nil)
		listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
		listTv:setAnchorPoint(ccp(0,0.5))
		listTv:setPosition(160,self.dialogHeight-390)
		listTv:setMaxDisToBottomOrTop(10)
		dialogBg:addChild(listTv)
	end

	-- 点击阴影区域关闭面板
    local function touchBackSpFunc()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchBackSpFunc)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(250)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg,-1)

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))

	self:initBtn(dialogBg, fontSize, layerNum, posY)
	self:show()

	return self.dialogLayer
end

function worldBaseSmallDialognew:initBtn(dialogBg, fontSize, layerNum, posY)
	local cNum = 6
	-- if self.data.type == 6 then
	-- 	G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 20), "BlackBg.png", CCRect(2,2,2,2), CCSizeMake(self.dialogWidth-15, 110), {anchorCcp=ccp(0.5, 0),opacity=255, childNum=cNum})
	-- end
	fontSize=G_getLS(22,20)

	local function onFavor()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		self:addToFavor()
	end
	local btn=G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth-45, self.dialogHeight-510), "", "newBtn_getSave.png", "newBtn_getSave.png", onFavor, {anchorCcp=ccp(0.5,0.5), childNum=cNum+1, touchNum=5, lbTag=1136, scale=0.6})


	
	-- 侦察按钮
	local function onScout()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		self:scout()
	end
	local btn=G_addBtn(self.bgLayer, self.layerNum, ccp(175, 0), "", "newBtn_lookAt.png", "newBtn_lookAt.png", onScout, {anchorCcp=ccp(0.5,0.5), childNum=cNum+1, touchNum=5, lbTag=1136})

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
	local btn=G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth - 175, 0), "", zcBtnPic, zcBtnPic, onClickRightBtn, {anchorCcp=ccp(0.5,0.5), childNum=cNum+1, touchNum=5, lbTag=1136})
end

--同军团协防
function worldBaseSmallDialognew:help()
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

function worldBaseSmallDialognew:showPlayerDetail()
	require "luascript/script/game/scene/gamedialog/worldBaseSmallDetailDialog"
	local detailDialog=worldBaseSmallDetailDialog:new(self.data)
	detailDialog:init(self.layerNum+1)
end

--收藏
function worldBaseSmallDialognew:addToFavor()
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
function worldBaseSmallDialognew:scout()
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
	      smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("reputation_scene_money_require"),true,self.layerNum+1)
	    end
	end
    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("city_info_scout_tip",{scoutRes}),nil,self.layerNum+1)
end


function worldBaseSmallDialognew:afterMapScout(mailData)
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

function worldBaseSmallDialognew:deathFight()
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
function worldBaseSmallDialognew:attack()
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
function worldBaseSmallDialognew:attackInvader()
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
function worldBaseSmallDialognew:sendMail()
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
function worldBaseSmallDialognew:enterBase()
	self:realClose()
	mainUI:changeToMyPort()
end

--因为要释放图片，所以重写realclose方法
function worldBaseSmallDialognew:realClose()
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
	G_rp("public/newNearSearchImage")
	G_rp("boatImage/worldMap/worldMapBtn")
	G_rp("boatImage/worldMap/richMineAndLandForm2")
	G_rp("boatImage/worldMap/worldMapBtn")
	G_rp("public/player/playerPhotoChange2")
	G_rp("public/armyUniform/armyUniformImage")
	CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/worldMap/richMineAndLandForm.plist")
end

function worldBaseSmallDialognew:showLandType()
	if(self.landTypeLayer)then
		do return end
	end
	local layerNum=self.layerNum + 1
	local function onClose()
		if(self.landTypeLayer)then
			self.landTypeLayer:removeFromParentAndCleanup(true)
			self.landTypeLayer=nil
		end
	end
	self.landTypeLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),onClose)
	self.landTypeLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.landTypeLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	self.landTypeLayer:setOpacity(120)
	self.landTypeLayer:setAnchorPoint(ccp(0.5,0.5))
	self.landTypeLayer:setPosition(ccp(0,0))
	self.dialogLayer:addChild(self.landTypeLayer,5)
	local bgHeight,tmpLb
	tmpLb=GetTTFLabelWrap(getlocal("world_ground_buff_title"),25,CCSizeMake(410,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	if(tmpLb:getContentSize().height>40)then
		bgHeight=400
	else
		bgHeight=375
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),onClose)
	dialogBg:setContentSize(CCSizeMake(450,bgHeight))
	dialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.landTypeLayer:addChild(dialogBg)
	local function getPositionByIndex(index)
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
	local groundList={}
	for i=1,9 do
		local groundX,groundY=getPositionByIndex(i)
		local gType=worldBaseVoApi:getGroundType(groundX,groundY)
		local function showGroundDetail()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			if(gType)then
				local tabStr={}
				local tabColor={}
				local td=smallDialog:new()
				local attackCfg=worldGroundCfg[gType]
				for k,v in pairs(attackCfg.attType) do
					local valueStr
					if(attackCfg.attValue[k]>0)then
						valueStr="+"..attackCfg.attValue[k]
						table.insert(tabColor,1,G_ColorGreen)
					else
						valueStr=attackCfg.attValue[k]
						table.insert(tabColor,1,G_ColorRed)
					end
					table.insert(tabColor,1,G_ColorWhite)
					table.insert(tabStr,1,getlocal("world_ground_effect_"..v).." "..valueStr.."%")
					table.insert(tabStr,1,"\n")
				end
				local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum+1,tabStr,25,tabColor,getlocal("world_ground_name_"..gType).." ("..groundX..","..groundY..")")
				sceneGame:addChild(dialog,layerNum+1)
			else
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_ground_no_ground"),30)
			end
		end
		local groundBg
		if(i==5)then
			groundBg=LuaCCScale9Sprite:createWithSpriteFrameName("rank1ItemBg.png",CCRect(20,20,10,10),showGroundDetail)
		else
			groundBg=LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg.png",CCRect(20,20,10,10),showGroundDetail)
		end
		groundBg:setTouchPriority(-(layerNum-1)*20-2)
		groundBg:setContentSize(CCSizeMake(120,65))
		local tmpX=(i - 1)%3*125 + 95
		local tmpY=bgHeight - 70 - math.floor((i - 1)/3)*70
		groundBg:setPosition(ccp(tmpX,tmpY))

		local groundIcon
		if(gType==nil)then
			groundIcon=CCSprite:createWithSpriteFrameName("world_ground_0.png")
		else
			groundIcon=CCSprite:createWithSpriteFrameName("world_ground_"..gType..".png")
		end
		groundIcon:setPosition(ccp(groundBg:getContentSize().width/2,groundBg:getContentSize().height/2-5))
		groundBg:addChild(groundIcon)
		dialogBg:addChild(groundBg)
		groundList[i]=groundBg
	end
	local direction=worldBaseVoApi:getAttackDirection(self.data.x,self.data.y,playerVoApi:getMapX(),playerVoApi:getMapY())
	if(direction==nil)then
		do return end
	end
	local arrowSP=G_getDirectionSp(direction)
	local bgPosX,bgPosY=groundList[direction]:getPosition()
	local bgSize=groundList[direction]:getContentSize()
	local posX,posY
	if(direction==1)then
		posX=bgPosX + bgSize.width/2
		posY=bgPosY - bgSize.height/2
	elseif(direction==2)then
		posX=bgPosX
		posY=bgPosY - bgSize.height/2
	elseif(direction==3)then
		posX=bgPosX - bgSize.width/2
		posY=bgPosY - bgSize.height/2
	elseif(direction==4)then
		posX=bgPosX + bgSize.width/2
		posY=bgPosY
	elseif(direction==5)then
		posX=bgPosX
		posY=bgPosY
	elseif(direction==6)then
		posX=bgPosX - bgSize.width/2
		posY=bgPosY
	elseif(direction==7)then
		posX=bgPosX + bgSize.width/2
		posY=bgPosY + bgSize.height/2
	elseif(direction==8)then
		posX=bgPosX
		posY=bgPosY + bgSize.height/2
	elseif(direction==9)then
		posX=bgPosX - bgSize.width/2
		posY=bgPosY + bgSize.height/2
	end
	arrowSP:setPosition(ccp(posX,posY))
	dialogBg:addChild(arrowSP)
	local buffDescLb=GetTTFLabelWrap(getlocal("world_ground_buff_title"),25,CCSizeMake(410,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	buffDescLb:setAnchorPoint(ccp(0,1))
	buffDescLb:setPosition(ccp(20,bgHeight - 250))
	dialogBg:addChild(buffDescLb)
	local posY=bgHeight - 250 - buffDescLb:getContentSize().height
	local attackCfg=worldBaseVoApi:getAttackGroundCfg(self.data.x,self.data.y)
	for k,v in pairs(attackCfg.attType) do
		local buffLb=GetTTFLabel(getlocal("world_ground_effect_"..v),23)
		buffLb:setAnchorPoint(ccp(0,1))
		buffLb:setPosition(ccp(20,posY))
		dialogBg:addChild(buffLb)

		local buffValue=attackCfg.attValue[k].."%"
		if(attackCfg.attValue[k]>=0)then
			buffValue="+"..buffValue
		end
		local buffValueLb=GetTTFLabel(buffValue,25)
		if(attackCfg.attValue[k]>0)then
			buffValueLb:setColor(G_ColorGreen)
		elseif(attackCfg.attValue[k]<0)then
			buffValueLb:setColor(G_ColorRed)
		end
		buffValueLb:setAnchorPoint(ccp(0,1))
		buffValueLb:setPosition(ccp(35 + buffLb:getContentSize().width,posY))
		dialogBg:addChild(buffValueLb)
		posY=posY-30
	end
end