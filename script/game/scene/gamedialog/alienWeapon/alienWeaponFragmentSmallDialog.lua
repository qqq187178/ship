--弹出异星武器碎片信息小面板
alienWeaponFragmentSmallDialog=smallDialog:new()

function alienWeaponFragmentSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.dialogWidth=550

	nc.parent=nil
	nc.fragmentID = nil --碎片ID

	self.ownNumLb = nil
	self.composeItem = nil
	return nc
end

--param fID: 碎片ID
--param layerNum: 显示层次
--param parent: 父UI
function alienWeaponFragmentSmallDialog:init(fID,layerNum,parent,hideBtn)
	self.fragmentID = fID
	self.layerNum=layerNum
	self.parent=parent
	self.isUseAmi = true --打开和关闭使用动画

	local fCfg,weaponCfg = alienWeaponVoApi:getWeaponFragmentCfgById(fID)
	if fCfg==nil or  weaponCfg==nil then
		do return end
	end
	local wID = fCfg.weaponId
	local weaponVo = alienWeaponVoApi:getWeaponVoById(wID)
    
    local nameSize=24
	self.dialogLayer=CCLayer:create()

	local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end

	--遮罩层
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
	touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
	local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(touchDialogBg,1)


	local function nilFunc()
	end

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),nilFunc)
    
    local dialogBgHeight = 60
    local btnMenu = CCMenu:create()
	
    if hideBtn~=true then
		if weaponVo == nil  then
			local function onClickComposeBtn()
				if G_checkClickEnable()==false then
					do return end
				else
					base.setWaitTime=G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)
				self:compose()
			end
			self.composeItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickComposeBtn,2,getlocal("alienWeapon_compose"),25)
			btnMenu:addChild(self.composeItem)

			local ownNum = alienWeaponVoApi:getWeaponFragmentNumById(self.fragmentID)
			if ownNum < fCfg.cost then
				self.composeItem:setEnabled(false)
			end
		end

		local function onClickDeComposeBtn()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			PlayEffect(audioCfg.mouseClick)
			self:deCompose()
		end

		local deComposeItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickDeComposeBtn,2,getlocal("decompose"),25)
		btnMenu:addChild(deComposeItem)

		btnMenu:alignItemsHorizontallyWithPadding(70)
		btnMenu:setTouchPriority(-(layerNum-1)*20-2)
		btnMenu:setPosition(ccp(self.dialogWidth/2, dialogBgHeight))
		dialogBg:addChild(btnMenu)
	end
    
    dialogBgHeight = 120

    if weaponVo ~= nil  then
    	local hadAWLb=GetTTFLabelWrap(getlocal("alienWeapon_hadWeapon"),nameSize-2,CCSizeMake(self.dialogWidth - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
		hadAWLb:setAnchorPoint(ccp(0,0))
		hadAWLb:setPosition(20,dialogBgHeight)
		dialogBg:addChild(hadAWLb)
	    hadAWLb:setColor(G_ColorGreenLine)

	    dialogBgHeight = dialogBgHeight + hadAWLb:getContentSize().height +20
    end

    local fromLb=GetTTFLabelWrap(getlocal("alienWeapon_fromDesc"..fCfg.from),nameSize-2,CCSizeMake(self.dialogWidth - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
	fromLb:setAnchorPoint(ccp(0,0))
	fromLb:setPosition(20,dialogBgHeight)
	dialogBg:addChild(fromLb)
    fromLb:setColor(G_ColorYellowPro)

    dialogBgHeight = dialogBgHeight + fromLb:getContentSize().height +20

	local descLb=GetTTFLabelWrap(alienWeaponVoApi:getWeaponFragmentDesc(wID),nameSize-2,CCSizeMake(self.dialogWidth - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
	descLb:setAnchorPoint(ccp(0,0))
	descLb:setPosition(20,dialogBgHeight)
	dialogBg:addChild(descLb)
    
    dialogBgHeight = dialogBgHeight + descLb:getContentSize().height + 140

	local iconBg = CCSprite:createWithSpriteFrameName(alienWeaponVoApi:getWeaponIconBg(weaponCfg.color))
	iconBg:setAnchorPoint(ccp(0.5,0.5))
	iconBg:setPosition(100,dialogBgHeight)
	dialogBg:addChild(iconBg)
	iconBg:setScale(1.4)

	local fragmentSp = CCSprite:createWithSpriteFrameName("alienWeapon_fragmentIcon.png")
	fragmentSp:setAnchorPoint(ccp(0,1))
	fragmentSp:setPosition(ccp(100 - iconBg:getContentSize().width * 1.4 * 0.5 + 10,dialogBgHeight+iconBg:getContentSize().height * 1.4 * 0.5 - 10))
	dialogBg:addChild(fragmentSp)

	local icon = CCSprite:createWithSpriteFrameName(alienWeaponVoApi:getWeaponPicById(wID))
	if icon == nil then
		icon = CCSprite:createWithSpriteFrameName("alienWeapon_aw1.png")
	end
	icon:setAnchorPoint(ccp(0.5,0.5))
	icon:setPosition(getCenterPoint(iconBg))
	iconBg:addChild(icon)
	icon:setScale((iconBg:getContentSize().width - 10)/icon:getContentSize().width)
	

    

    local nameX = iconBg:getPositionX()+iconBg:getContentSize().width
    local nameWidth = self.dialogWidth - nameX  - 20
	local nameLb=GetTTFLabelWrap(alienWeaponVoApi:getFragmentName(fID),nameSize,CCSizeMake(nameWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	nameLb:setAnchorPoint(ccp(0,0))
	nameLb:setPosition(nameX,iconBg:getPositionY() + 30)
	dialogBg:addChild(nameLb)
	nameLb:setColor(alienWeaponVoApi:getWeaponLbColorByCfg(weaponCfg.color))
    
    --碎片数量
	local ownNum = alienWeaponVoApi:getWeaponFragmentNumById(fID)
	self.ownNumLb = GetTTFLabel(getlocal("propOwned")..ownNum, nameSize)
	self.ownNumLb:setAnchorPoint(ccp(0,1))
	self.ownNumLb:setPosition(nameX,iconBg:getPositionY()-30)
	dialogBg:addChild(self.ownNumLb)
    
    
    dialogBgHeight = dialogBgHeight + 100

    self.bgLayer=dialogBg
	self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth,dialogBgHeight))
	self:show()
	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(self.bgLayer,2);
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-2)
	self.dialogLayer:setBSwallowsTouches(true)


	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(ccp(0,0))
end

function alienWeaponFragmentSmallDialog:compose()
	local fCfg,weaponCfg = alienWeaponVoApi:getWeaponFragmentCfgById(self.fragmentID)
	if fCfg==nil or  weaponCfg==nil then
		do return end
	end
	local ownNum = alienWeaponVoApi:getWeaponFragmentNumById(self.fragmentID)
	local wID = fCfg.weaponId
	local weaponVo = alienWeaponVoApi:getWeaponVoById(wID)
	if weaponVo ~= nil then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage12005"),30)
	elseif ownNum < tonumber(fCfg.cost) then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienWeapon_composeNotEnought"),30)
	else
		local function afterCompose()
			self:refresh()
	    end
	    alienWeaponVoApi:fragmentCompose(self.fragmentID,afterCompose,self.layerNum + 1)
	end
end

function alienWeaponFragmentSmallDialog:deCompose()
	require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponFragmentDecomposeDialog"
	local smallDialog=alienWeaponFragmentDecomposeDialog:new()
	smallDialog:init(self.fragmentID,self.layerNum + 1,self)
end

function alienWeaponFragmentSmallDialog:refresh()
	local ownNum = alienWeaponVoApi:getWeaponFragmentNumById(self.fragmentID)
	if ownNum > 0 then
		self.ownNumLb:setString(getlocal("propOwned")..ownNum)
		local fCfg,weaponCfg = alienWeaponVoApi:getWeaponFragmentCfgById(self.fragmentID)
		if fCfg==nil or  weaponCfg==nil then
			do return end
		end
		if self.composeItem and ownNum < fCfg.cost then
			self.composeItem:setEnabled(false)
		end
	else
		self:close()
	end
end


function alienWeaponFragmentSmallDialog:dispose()

	self.dialogWidth=nil

	self.parent=nil
	self.fragmentID = nil --碎片ID

	self.ownNumLb = nil
	self.composeItem = nil
end