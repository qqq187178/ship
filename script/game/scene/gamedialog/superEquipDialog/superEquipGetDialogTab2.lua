superEquipGetDialogTab2={}

function superEquipGetDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.numCfg = nil
	self.freeFlag = nil--当前是否显示为免费，刷新时需要重置按钮文字
	self.freeFlagxitu = nil
	self.freeBtnItem = nil--刷新时需要重置按钮文字的按钮
	self.freeBtnItemxitu = nil
	self.freeIcon = nil
	self.freeCost = nil

	self.freeIconxitu = nil
	self.freeCostxitu = nil

	self.iconArr = {}
	self.costLabArr = {}
	self.posxArr = {}
	self.posyArr = {}
	self.cost2LabArr = {}
	self.labV = {}
	self.lineSpArr = {}

	self.lastGetType = nil--上一次抽取的消费方式
	self.lastGetIndex= nil--上一次抽取的index

	self.jiange = 28
	self.addParticleTb=nil --添加的粒子
	self.rewardLayer = nil --获取面板
	self.childLayer = nil--获取面板的子面板
	self.getTimeTick = nil--给后端发送抽取请求的等待时间

	spriteController:addPlist("public/alienStone/alienStoneImage.plist")
    spriteController:addTexture("public/alienStone/alienStoneImage.pvr.ccz")
	return nc
end

function superEquipGetDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTableView()
	return self.bgLayer
end

function superEquipGetDialogTab2:initTableView()
	self.numCfg = superEquipVoApi:getEquipNumCfg(true)
	if G_isIphone5() == false and G_isIphoneX() == false then
		self.jiange = 15
	end
	self:initDesc()
	self:initGemGet()
	self:initMoneyGet()
	local hd= LuaEventHandler:createHandler(function(...) do return end end)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,400),nil)
end

function superEquipGetDialogTab2:initDesc()
	local girlDescBg=LuaCCScale9Sprite:createWithSpriteFrameName("redEquip_blackBg.png",CCRect(37,37,6,6),function () end)
	girlDescBg:setContentSize(CCSizeMake(488,235))
	girlDescBg:setAnchorPoint(ccp(0,1))
	girlDescBg:setPosition(20,G_VisibleSizeHeight-215)
    self.bgLayer:addChild(girlDescBg)

	local girlImg=CCSprite:createWithSpriteFrameName("alien_stone_shop_girl.png")
	girlImg:setAnchorPoint(ccp(0.5,0))
	girlImg:setFlipX(true)
	girlImg:setPosition(girlDescBg:getContentSize().width,0)
    girlDescBg:addChild(girlImg)
 
	local descStr
	if base.harmonyversion == 1 then
		local systemCfg = G_getShenHeAward("sequip",true)
        local sureGetReward = FormatItem(systemCfg)[1]
		descStr = getlocal("harmony_redEquip_getDesc",{sureGetReward.name,sureGetReward.name,sureGetReward.name})
	else
		descStr=getlocal("redEquip_getDesc")
	end
	local desTv, desLabel = G_LabelTableView(CCSizeMake(girlDescBg:getContentSize().width-40-girlImg:getContentSize().width/2, girlDescBg:getContentSize().height - 45),descStr,G_t5,kCCTextAlignmentLeft)
	desTv:setAnchorPoint(ccp(0,0))
	desTv:setPosition(ccp(30, 25))
	girlDescBg:addChild(desTv)
	desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
	desTv:setMaxDisToBottomOrTop(50)	

	local ssx=girlDescBg:getContentSize().width-50
	local ssy=120
	G_addHistoryBtn(9,self.bgLayer,self.layerNum,G_VisibleSizeWidth-100,50,"aliencampsite_history_v2.png")
	G_addRateBtn(self.bgLayer,"cjzbred",self.layerNum,110,G_VisibleSizeHeight-190)
end

--钻石消耗
function superEquipGetDialogTab2:initGemGet()
	local bgSize=CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight * 0.3 - 30)
	local backgroundCenterY = G_VisibleSizeHeight * 0.3+self.jiange - bgSize.height/2

	local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("redEquip_get_bgRed.png",CCRect(113,141,2,2),function () end)
	if G_VisibleSizeHeight==960 then
		contentBg:setContentSize(CCSizeMake(278,490))
	else
		contentBg:setContentSize(CCSizeMake(278,550))
	end
	contentBg:setAnchorPoint(ccp(1,1))
	contentBg:setPosition(G_VisibleSizeWidth-25,G_VisibleSizeHeight-215-235-15)
	contentBg:setTag(151)
	self.bgLayer:addChild(contentBg)

	if base.harmonyversion == 1 then
        local systemCfg = G_getShenHeAward("sequip",true)
        local sureGetReward = FormatItem(systemCfg)[1]
	    local addLb1 = GetTTFLabelWrap(getlocal("harmony_redEquip",{sureGetReward.name}),G_t10,CCSizeMake(G_VisibleSizeWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	    addLb1:setFontSize(20)
        addLb1:setAnchorPoint(ccp(0,0.5))
        addLb1:setPosition(ccp(40,50))
        self.bgLayer:addChild(addLb1)
    end

    local chestIcon=CCSprite:createWithSpriteFrameName("redEquip_lotteryGold.png")
	chestIcon:setAnchorPoint(ccp(0.5,1))
	chestIcon:setPosition(contentBg:getContentSize().width/2,contentBg:getContentSize().height-15)
	contentBg:addChild(chestIcon)

    local textSize=25
    local costOne = redEquipVoApi:getEquipCost(1,1)---- 获取当前使用钻石抽取1次的消耗
    local function getOneByGem()
    	self:btnClickToGet(1,1)
	end
    
    if costOne > 0 then
	    self.freeFlag = 0
	else
		self.freeFlag = 1
    end
    
    if base.harmonyversion == 1 then
    	self.freeBtnItem=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",getOneByGem,nil,self.freeFlag == 0  and getlocal("harmony_equiplabBuy",{self.numCfg[1][1]}) or getlocal("daily_lotto_tip_2"),G_t8,6)
    else
		self.freeBtnItem=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",getOneByGem,nil,self.freeFlag == 0  and getlocal("redEquip_getBtnLb",{self.numCfg[1][1]}) or getlocal("daily_lotto_tip_2"),G_t8,6)
	end
	self.freeBtnItem:setAnchorPoint(ccp(0,0))
	local oneBtn=CCMenu:createWithItem(self.freeBtnItem)
	oneBtn:setAnchorPoint(ccp(0,0))
	local oneBtnX = contentBg:getContentSize().width/2-self.freeBtnItem:getContentSize().width/2
    local oneBtnY = chestIcon:getPositionY()-chestIcon:getContentSize().height - 35 - self.freeBtnItem:getContentSize().height
	oneBtn:setPosition(ccp(oneBtnX,oneBtnY))
    oneBtn:setTouchPriority(-(self.layerNum-1)*20-5)
	contentBg:addChild(oneBtn)

    local iconGoldX = oneBtnX + 55
    self.freeIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
	local iconGoldY = oneBtnY + self.freeBtnItem:getContentSize().height + self.freeIcon:getContentSize().height/2
	self.freeIcon:setAnchorPoint(ccp(0,0.5))
	self.freeIcon:setPosition(ccp(iconGoldX,iconGoldY))
	contentBg:addChild(self.freeIcon)
    
	self.freeCost=GetTTFLabel(FormatNumber(costOne),G_t11)
	self.freeCost:setAnchorPoint(ccp(0,0.5))
	if playerVoApi:getGems() < costOne then
		self.freeCost:setColor(G_notOwnedColor)
	else
		self.freeCost:setColor(G_attributeColor)
	end
	self.iconArr[1] = self.freeIcon
	self.costLabArr[1] = self.freeCost
	self.posxArr[1] = iconGoldX + self.freeIcon:getContentSize().width
	self.posyArr[1] = iconGoldY
	self.labV[1] = true
	self.freeCost:setPosition(ccp(self.posxArr[1], iconGoldY))
	contentBg:addChild(self.freeCost)
	self.freeCost:setTag(11)

	if self.freeFlag == 1 then
		G_addRectFlickerSec(self.freeBtnItem,5,10)
		local btnLb = tolua.cast(self.freeBtnItem:getChildByTag(6),"CCLabelTTF")
		btnLb:setColor(G_ColorGreenLine)
		self.freeIcon:setVisible(false)
		self.freeCost:setVisible(false)
		self.labV[1] = false
	end

    
	local function getManyByGem()
		self:btnClickToGet(1,2)
	end
	local manyItem
	if base.harmonyversion == 1 then
	    manyItem=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",getManyByGem,2,getlocal("harmony_equiplabBuy",{self.numCfg[1][2]}),G_t8)
	else
		manyItem=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",getManyByGem,2,getlocal("redEquip_getBtnLb",{self.numCfg[1][2]}),G_t8)
	end
	manyItem:setAnchorPoint(ccp(0,0))
	local manyBtn=CCMenu:createWithItem(manyItem)
	manyBtn:setAnchorPoint(ccp(0,0))
	local manyBtnY = oneBtnY - G_is5x(60,30) - manyItem:getContentSize().height
	manyBtn:setPosition(ccp(oneBtnX,manyBtnY))
    manyBtn:setTouchPriority(-(self.layerNum-1)*20-6)
	contentBg:addChild(manyBtn)

    local iconGold2=CCSprite:createWithSpriteFrameName("IconGold.png")
    local iconGoldY2 = manyBtnY + manyItem:getContentSize().height + iconGold2:getContentSize().height/2
	iconGold2:setAnchorPoint(ccp(0,0.5))
	iconGold2:setPosition(ccp(iconGoldX,iconGoldY2))
	contentBg:addChild(iconGold2)
    
    local costMany = redEquipVoApi:getEquipCost(1,2)---- 获取当前使用钻石抽取多次的消耗
	local costLbMany=GetTTFLabel(costMany,G_t11)
	costLbMany:setAnchorPoint(ccp(0,0.5))
	if playerVoApi:getGems() < costMany then
		costLbMany:setColor(G_notOwnedColor)
	else
		costLbMany:setColor(G_attributeColor)
	end
	
	self.iconArr[2] = iconGold2
	self.costLabArr[2] = costLbMany
	self.posxArr[2] = iconGoldX + iconGold2:getContentSize().width
	self.posyArr[2] = iconGoldY2
	self.labV[2] = true
	costLbMany:setPosition(ccp(self.posxArr[2],iconGoldY2))
	contentBg:addChild(costLbMany)
	costLbMany:setTag(12)
end

--稀土消耗
function superEquipGetDialogTab2:initMoneyGet()
	local bgSize=CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight * 0.3 - 30)
	local backgroundCenterY = G_VisibleSizeHeight * 0.6+self.jiange - bgSize.height/2
	
	local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("redEquip_get_bgBlue.png",CCRect(113,141,2,2),function () end)
	if G_VisibleSizeHeight==960 then
		contentBg:setContentSize(CCSizeMake(278,490))
	else
		contentBg:setContentSize(CCSizeMake(278,550))
	end
	contentBg:setAnchorPoint(ccp(0,1))
	contentBg:setPosition(25,G_VisibleSizeHeight-215-235-15)
	contentBg:setTag(152)
	self.bgLayer:addChild(contentBg)

	local chestIcon=CCSprite:createWithSpriteFrameName("redEquip_lotteryBlue.png")
	chestIcon:setAnchorPoint(ccp(0.5,1))
	chestIcon:setPosition(contentBg:getContentSize().width/2,contentBg:getContentSize().height-15)
	contentBg:addChild(chestIcon)

    local costOne = redEquipVoApi:getEquipCost(2,1)-- 获取当前使用稀土抽取1次的消耗
    local function getOneByMoney()
    	self:btnClickToGet(2,1)	
	end
	if costOne > 0 then
	    self.freeFlagxitu = 0
	else
		self.freeFlagxitu = 1
    end
    if base.harmonyversion == 1 then
    	self.freeBtnItemxitu=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",getOneByMoney,nil,self.freeFlagxitu == 0 and getlocal("harmony_redEquipBuy",{self.numCfg[2][1]}) or getlocal("daily_lotto_tip_2"),G_t8,6)
    else
		self.freeBtnItemxitu=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",getOneByMoney,nil,self.freeFlagxitu == 0 and getlocal("redEquip_getBtnLb",{self.numCfg[2][1]}) or getlocal("daily_lotto_tip_2"),G_t8,6)
	end
	self.freeBtnItemxitu:setAnchorPoint(ccp(0,0))
	local oneBtn=CCMenu:createWithItem(self.freeBtnItemxitu)
	oneBtn:setAnchorPoint(ccp(0,0))
	local oneBtnX = contentBg:getContentSize().width/2-self.freeBtnItem:getContentSize().width/2
    local oneBtnY = chestIcon:getPositionY()-chestIcon:getContentSize().height - 35 - self.freeBtnItem:getContentSize().height
	oneBtn:setPosition(ccp(oneBtnX,oneBtnY))
    oneBtn:setTouchPriority(-(self.layerNum-1)*20-7)
	contentBg:addChild(oneBtn)
	

	local iconGoldX = oneBtnX + 55
    self.freeIconxitu=CCSprite:createWithSpriteFrameName("resource_gold.png")
	local iconGoldY = oneBtnY + self.freeBtnItemxitu:getContentSize().height + self.freeIconxitu:getContentSize().height/2
	self.freeIconxitu:setAnchorPoint(ccp(0,0.5))
	self.freeIconxitu:setPosition(ccp(iconGoldX,iconGoldY))
	contentBg:addChild(self.freeIconxitu)

	self.freeCostxitu=GetTTFLabel(FormatNumber(costOne),G_t11)
	self.freeCostxitu:setAnchorPoint(ccp(0,0.5))
	if playerVoApi:getGold() < costOne then
		self.freeCostxitu:setColor(G_notOwnedColor)
	else
		self.freeCostxitu:setColor(G_attributeColor)
	end

	self.iconArr[3] = self.freeIconxitu
	self.costLabArr[3] = self.freeCostxitu
	self.posxArr[3] = iconGoldX + self.freeIconxitu:getContentSize().width
	self.posyArr[3] = iconGoldY
	self.labV[3] = true
	self.freeCostxitu:setPosition(ccp(self.posxArr[3],iconGoldY))
	contentBg:addChild(self.freeCostxitu)
	self.freeCostxitu:setTag(21)

	if self.freeFlagxitu == 1 then
		G_addRectFlickerSec(self.freeBtnItemxitu,5,10)
		local btnLb = tolua.cast(self.freeBtnItemxitu:getChildByTag(6),"CCLabelTTF")
		btnLb:setColor(G_ColorGreenLine)
		self.freeIconxitu:setVisible(false)
		self.freeCostxitu:setVisible(false)
		self.labV[3] = false
	end
    
    local manyBtnY = backgroundCenterY - bgSize.height/2 + 20
	local function getManyByMoney()
		self:btnClickToGet(2,2)
	end
	local manyItem
    if base.harmonyversion == 1 then
    	manyItem=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",getManyByMoney,nil,getlocal("harmony_redEquipBuy",{self.numCfg[2][2]}),G_t8)
    else
		manyItem=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",getManyByMoney,nil,getlocal("redEquip_getBtnLb",{self.numCfg[2][2]}),G_t8)
	end
	manyItem:setAnchorPoint(ccp(0,0))
	local manyBtn=CCMenu:createWithItem(manyItem)
	manyBtn:setAnchorPoint(ccp(0,0))
	local manyBtnY = oneBtnY - G_is5x(60,30) - manyItem:getContentSize().height
	manyBtn:setPosition(ccp(oneBtnX,manyBtnY))
    manyBtn:setTouchPriority(-(self.layerNum-1)*20-8)
	contentBg:addChild(manyBtn)
	

	local iconGold2=CCSprite:createWithSpriteFrameName("resource_gold.png")
    local iconGoldY2 = manyBtnY + manyItem:getContentSize().height + iconGold2:getContentSize().height/2
	iconGold2:setAnchorPoint(ccp(0,0.5))
	iconGold2:setPosition(ccp(iconGoldX,iconGoldY2))
	contentBg:addChild(iconGold2)
    
    local costMany = redEquipVoApi:getEquipCost(2,2)-- 获取当前使用稀土抽取多次的消耗
	local costLbMany=GetTTFLabel(FormatNumber(costMany),G_t11)
	costLbMany:setAnchorPoint(ccp(0,0.5))
	if playerVoApi:getGold() < costMany then
		costLbMany:setColor(G_notOwnedColor)
	else
		costLbMany:setColor(G_attributeColor)
	end
	self.iconArr[4] = iconGold2
	self.costLabArr[4] = costLbMany
	self.posxArr[4] = iconGoldX + iconGold2:getContentSize().width
	self.posyArr[4] = iconGoldY2
	self.labV[4] = true
	costLbMany:setPosition(ccp(self.posxArr[4],iconGoldY2))
	contentBg:addChild(costLbMany)
	costLbMany:setTag(22)

	-- self:showAcCost()
end

--玩家点击按钮后，往后台发送请求
function superEquipGetDialogTab2:btnClickToGet(costType,numIndex)
	local cost =  redEquipVoApi:getEquipCost(costType,numIndex) -- 获取当前使用钻石/稀土抽取1次/多次的消耗
	-- local acVo = activityVoApi:getActivityVo("superEquipOff")
	-- if acVo and activityVoApi:isStart(acVo) then
	-- 	local costNumArr = {
	-- 		{
	-- 			acSuperEquipOffVoApi:getCostGold(),
	-- 			acSuperEquipOffVoApi:getCostGold2()
	-- 		},
	-- 		{
	-- 			acSuperEquipOffVoApi:getCostXiTu(),
	-- 			acSuperEquipOffVoApi:getCostXiTu2()
	-- 		}	
	-- 	}
	-- 	cost = costNumArr[costType][numIndex]
	-- end
	if cost > 0 then
		if costType == 1 and playerVoApi:getGems() < cost then--钻石不足
		    self:disposeRewardLayer()
	        GemsNotEnoughDialog(nil,nil,cost - playerVoApi:getGems(),self.layerNum+1,cost)
	        do return end
		elseif costType == 2 and playerVoApi:getGold() < cost then -- 稀土不足
			smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage9101"),nil,self.layerNum+1) 
	        self:disposeRewardLayer()
	        do return end
		end
	end
	local num = superEquipVoApi:getEquipNumCfg(true)[costType][numIndex]
	local hadTotalNum = superEquipVoApi:getEquipTotalNum()
	if num > 0 and  hadTotalNum + num > 150 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_canNotGetMore_need"),30)
		self:disposeRewardLayer()
		do return end
	end

	local function sureCallback( ... )

		
		self.lastGetType = costType
		self.lastGetIndex = numIndex

		
		local sendType
		if costType == 1 then
			sendType = "gold"
		elseif costType == 2 then
			sendType = "r5"
		end
		if sendType then
		    local function onRequestEnd(fn,data)
				local ret,sData=base:checkServerData(data)
				if ret==true then
					if sData and sData.data and sData.data.reward then
						local rewardTb = {}
			            for k,v in pairs(sData.data.reward) do
			                local award = FormatItem(v)
			                award = award[1]
			                table.insert(rewardTb,award)
			            end
						for k,v in pairs(rewardTb) do
							if v.type ~= "se" then
								G_addPlayerAward(v.type,v.key,v.id,v.num)
							end
						end
						if base.harmonyversion == 1 and sData.data.hReward then
							local hReward = FormatItem(sData.data.hReward[1])[1]
							G_addPlayerAward(hReward.type,hReward.key,hReward.id,hReward.num)
						end
						if costType == 1 then
							playerVoApi:setGems(playerVoApi:getGems() - cost)
						elseif costType == 2 then
			                playerVoApi:setGold(playerVoApi:getGold() - cost)
			            end

						redEquipVoApi:afterGetEquip(rewardTb,costType,numIndex)--刷新数据
						self:showGetReward(rewardTb, self.layerNum+1)
						self:update()--刷新面板
						if otherGuideMgr.isGuiding == true then
							otherGuideMgr:toNextStep()
						end
						if base.playIntegrateSwitch == 1 then
							eventDispatcher:dispatchEvent("playIntegrate.resetIcon")
						end
					end
				else
					self:disposeRewardLayer()
				end
				self.getTimeTick = nil
			end
			socketHelper:redEquipLottery(onRequestEnd,costType,num,cost,(cost==0)and 1 or 0)
			self.getTimeTick = 1
		end
		
	end
	if base.harmonyversion == 0 and numIndex>1 then
		local tyeStr=""
		local costStr=cost
		if costType == 1 then
			tyeStr = getlocal("gem")

		elseif costType == 2 then
			sendType = getlocal("money")
			costStr=FormatNumber(cost)
		end

		smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallback,getlocal("dialog_title_prompt"),getlocal("sure_To_lottery",{costStr,tyeStr,num}),nil,self.layerNum+2)
	else
		sureCallback()
	end
	
end

function superEquipGetDialogTab2:showGetReward(item,layerNum)
	if self.rewardLayer == nil then
        self.rewardLayer = CCLayer:create()
	    sceneGame:addChild(self.rewardLayer,layerNum)

	    local function callback()
	     
	    end
	    local sceneSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
		sceneSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	    sceneSp:setAnchorPoint(ccp(0,0))
	    sceneSp:setPosition(ccp(0,0))
	    sceneSp:setTouchPriority(-(layerNum-1)*20-1)
	    self.rewardLayer:addChild(sceneSp)
	    -- if G_isIphone5()==true then
	    --     sceneSp:setScaleY(1.2)
	    -- end
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	    local bigBg=LuaCCSprite:createWithFileName("public/superEquip/superEquipGetBigBg.jpg",callback)
	    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	    bigBg:setAnchorPoint(ccp(0.5,0.5))
	    bigBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
	    self.rewardLayer:addChild(bigBg)
	    local fadeTo = CCFadeTo:create(1.5, 100)
        local fadeBack = CCFadeTo:create(1.5, 255)
        local acArr = CCArray:create()
        acArr:addObject(fadeTo)
        acArr:addObject(fadeBack)
        local seq = CCSequence:create(acArr)
        bigBg:runAction(CCRepeatForever:create(seq))
        
        
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGetBg.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2 - 200))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS)
	end
	self:clearChildLayer()
	self.childLayer = CCLayer:create()
	self.rewardLayer:addChild(self.childLayer)
	self.addParticleTb = {}

    local function callback1()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup1.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS,10)
        table.insert(self.addParticleTb,particleS)
        local particleS2 = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup2.plist")
        particleS2:setPositionType(kCCPositionTypeFree)
        particleS2:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS2:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS2,11)
        table.insert(self.addParticleTb,particleS2)
    end

    local function callback2()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup3.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardLayer:addChild(particleS,12)
        table.insert(self.addParticleTb,particleS)
    end

	-- 抽奖的亮晶晶特效
	local function showLotteryStarParticle(parent)
		if parent then
			-- 按钮点击加粒子特效
	        -- local starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
	        -- starParticleS:setPosition(getCenterPoint(parent))
	        -- starParticleS:setScale(1.5)
	        -- parent:addChild(starParticleS,5)
	        -- table.insert(self.addParticleTb,starParticleS)
		end
	end


	-- 抽奖的亮晶晶特效
	local function showBgParticle(parent,pos,equipID,order)
		if parent then
			-- local equipCfg = superEquipVoApi:getEquipCfgById(equipID)
			-- local color = equipCfg.color
			local particleName = "public/superEquip/superEquipGetred.plist"
			-- if color == 2 then
			-- 	particleName = "public/superEquip/superEquipGetgreen.plist"
			-- elseif color == 3 then
			-- 	particleName = "public/superEquip/superEquipGetblue.plist"
			-- elseif color == 4 then
			-- 	particleName = "public/superEquip/superEquipGetpurple.plist"
			-- elseif color == 5 then
			-- 	particleName = "public/superEquip/superEquipGetyellow.plist"
			-- end
	        local starParticleS = CCParticleSystemQuad:create(particleName)
	        starParticleS:setPosition(pos)
	        parent:addChild(starParticleS,order)
	        table.insert(self.addParticleTb,starParticleS)
		end
	end
    
    
    local callFunc1=CCCallFunc:create(callback1)
    local callFunc2=CCCallFunc:create(callback2)
    

    local acArr=CCArray:create()
	local function callback3()
        local titleBg = CCSprite:createWithSpriteFrameName("attribute_title.png")
	    titleBg:setPosition(self.rewardLayer:getContentSize().width/2 + 20,self.rewardLayer:getContentSize().height - 120)
	    self.childLayer:addChild(titleBg)

	    local gsize = 30
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            gsize = 16
        end

        local lb=GetTTFLabel(getlocal("superEquip_getNewEquipDesc"),G_t9)
        lb:setPosition(getCenterPoint(titleBg))
        titleBg:addChild(lb)

        if base.harmonyversion == 1 and self.lastGetType == 1 then
        	titleBg:setPosition(self.rewardLayer:getContentSize().width/2 + 20,self.rewardLayer:getContentSize().height - titleBg:getContentSize().height/2)
        	local num = superEquipVoApi:getEquipNumCfg(true)[self.lastGetType][self.lastGetIndex]

        	local systemCfg = G_getShenHeAward("sequip",true)
	        local sureGetReward = FormatItem(systemCfg)[1]
	        local addLb=GetTTFLabel(getlocal("sh_activity_equipSearch_buy_award",{sureGetReward.name,sureGetReward.num * num}),22)
	        addLb:setPosition(ccp(lb:getPositionX(), lb:getPositionY() - lb:getContentSize().height - 10))
	        -- addLb:setColor(G_ColorEquipBlue)
	        titleBg:addChild(addLb)

		    local addLb = GetTTFLabel(getlocal("harmony_redEquip",{sureGetReward.name}),G_t10)
		    addLb:setFontSize(20)
	        addLb:setAnchorPoint(ccp(0,0.5))
	        -- addLb:setColor(G_ColorYellow2)
	        addLb:setPosition(ccp(35,80-10))
	        self.childLayer:addChild(addLb)
        end

		local function callback31()
            local function ok( ... )
            	self:disposeRewardLayer()
			end

            local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",ok,nil,getlocal("coverFleetBack"),G_t8)
            local okBtn=CCMenu:createWithItem(okItem)
            okBtn:setTouchPriority(-(layerNum-1)*20-2)
            okBtn:setAnchorPoint(ccp(1,0.5))
            okBtn:setPosition(ccp(G_VisibleSizeWidth/2-180,150))
            self.childLayer:addChild(okBtn,11)

            local function continueGet( ... )
                -- self:clearChildLayer()
                self:btnClickToGet(self.lastGetType,self.lastGetIndex)
			end

            local conItem
            if base.harmonyversion == 1 then
            	local tipStr
            	if self.lastGetType == 1 then
            		tipStr = getlocal("harmony_equiplabBuy",{self.numCfg[1][self.lastGetIndex]})
            		conItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",continueGet,nil,tipStr,G_t8)
            	else
            		tipStr = getlocal("harmony_redEquipBuy",{self.numCfg[2][self.lastGetIndex]})
            		conItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",continueGet,nil,tipStr,G_t8)
            	end
            	
            else
            	conItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",continueGet,nil,getlocal("redEquip_getBtnLb",{self.numCfg[self.lastGetType][self.lastGetIndex]}),G_t8)
            end
            local conBtn=CCMenu:createWithItem(conItem)
            conBtn:setTouchPriority(-(layerNum-1)*20-2)
            conBtn:setAnchorPoint(ccp(0,0.5))
            conBtn:setPosition(ccp(G_VisibleSizeWidth/2+180,150))
            self.childLayer:addChild(conBtn,12)
            
            local iconX,iconY
            local iconImg
            if self.lastGetType == 1 then
            	iconImg = "IconGold.png"
            elseif self.lastGetType == 2 then
            	iconImg = "resource_gold.png"
            end
            local icon=CCSprite:createWithSpriteFrameName(iconImg)
            iconX = G_VisibleSizeWidth/2+135
            iconY = 200

			icon:setAnchorPoint(ccp(0,0.5))
			icon:setPosition(ccp(iconX,iconY))
			self.childLayer:addChild(icon)
		    
		    local cost = redEquipVoApi:getEquipCost(self.lastGetType,self.lastGetIndex)---- 获取当前使用钻石/稀土抽取的消耗
			local costLb
			if self.lastGetType == 1 then
				costLb=GetTTFLabel(cost,G_t11)
            	if playerVoApi:getGems() < cost then
					costLb:setColor(G_notOwnedColor)
				else
					costLb:setColor(G_attributeColor)
				end
            elseif self.lastGetType == 2 then
            	costLb=GetTTFLabel(FormatNumber(cost),G_t11)
            	if playerVoApi:getGold() < cost then
					costLb:setColor(G_notOwnedColor)
				else
					costLb:setColor(G_attributeColor)
				end
            end
            costLb:setAnchorPoint(ccp(0,0.5))
            costLb:setPosition(ccp(iconX + icon:getContentSize().width,iconY))
            self.childLayer:addChild(costLb)
            self:showCostUpdata(self.lastGetType, self.lastGetIndex,icon, costLb, self.childLayer)
        end
        local posCfg,iconSc
		if SizeOfTable(item) == 1 then
			posCfg = {{G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+50}}
			iconSc= 1.2
		else
			posCfg = {
			{G_VisibleSizeWidth/2 - 200,G_VisibleSizeHeight/2 + 100 + 30},
			{G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+250 + 30},
			{G_VisibleSizeWidth/2 + 200,G_VisibleSizeHeight/2+100 + 30},
			{G_VisibleSizeWidth/2-130,G_VisibleSizeHeight/2-120 + 30},
			{G_VisibleSizeWidth/2+130,G_VisibleSizeHeight/2-120 + 30}
		    }
		    iconSc= 1.2
		end

		local index = 1
		local equipIdTb = {}

		local function showItemInfo(tag)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipInfoDialog"
            local smallDialog=superEquipInfoDialog:new()
            smallDialog:init(layerNum+1,equipIdTb[tag],4)
        end

        local gsize = 28
	    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
	    	gsize = 20
	    end
		for k,v in pairs(item) do
			-- local len = v.num
			-- for i=1,len do
				local mIcon
				if v.type == "se" then
					mIcon=superEquipVoApi:getEquipIconNoBg(v.key,G_t11,nil,showItemInfo)
					mIcon:setTouchPriority(-(layerNum-1)*20-5)
					table.insert(equipIdTb,v.key)
				else
					mIcon = G_getItemIcon(v,100,true,self.layerNum+1,nil,nil,nil,nil,nil,true)
					mIcon:setTouchPriority(-(layerNum-1)*20-5)

					local propNameLb = GetTTFLabelWrap(v.name,G_t5,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
					propNameLb:setAnchorPoint(ccp(0.5,1))
					propNameLb:setPosition(50,-5)
					propNameLb:setScale(1/mIcon:getScale())
					mIcon:addChild(propNameLb)
				end
				mIcon:setTag(index)
		        if mIcon then
		            mIcon:setScale(0)
		            mIcon:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
		            self.childLayer:addChild(mIcon,20+index)
		            local ccMoveTo = CCMoveTo:create(0.2,CCPointMake(posCfg[index][1],posCfg[index][2]))
		            local ccScaleTo = CCScaleTo:create(0.2,iconSc)
		            local callFunc3=CCCallFuncN:create(callback31)
		            local moveAndScaleArr=CCArray:create()
					moveAndScaleArr:addObject(ccMoveTo)
					moveAndScaleArr:addObject(ccScaleTo)
					local moveAndScaleSpawn=CCSpawn:create(moveAndScaleArr)
					local function addParticle(icon)
						local tag = icon:getTag()
						showLotteryStarParticle(icon)
						showBgParticle(self.childLayer,ccp(icon:getPosition()),equipIdTb[tag],10+tag)
					end
					local callFunParticle = CCCallFuncN:create(addParticle)
		            local iconAcArr=CCArray:create()
		            iconAcArr:addObject(moveAndScaleSpawn)
		            iconAcArr:addObject(callFunParticle)
		            index = index + 1
		            if index > SizeOfTable(posCfg) then
		            	index = 1
		            	iconAcArr:addObject(callFunc3)
		            end  
		            local seq=CCSequence:create(iconAcArr)
		            mIcon:runAction(seq)
		        end
			-- end
		end
        
    end
	local callFunc3=CCCallFunc:create(callback3)
	local delay = CCDelayTime:create(0.5)
	acArr:addObject(callFunc1)
	acArr:addObject(delay)
	acArr:addObject(callFunc2)
    acArr:addObject(callFunc3)
    local seq=CCSequence:create(acArr)
    self.rewardLayer:runAction(seq)

end

function superEquipGetDialogTab2:showCostUpdata(costType, numIndex, iconSp, costLab, cell)
	-- local acVo = activityVoApi:getActivityVo("superEquipOff")
	local px = costLab:getPositionX()
	local py = costLab:getPositionY()
	-- if acVo and activityVoApi:isStart(acVo) then
	-- 	local isGold = costType==1
	-- 	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	-- 	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	-- 	spriteController:addPlist("boatImage/mainUi/activity/acsuperEquipOff.plist")
 --    	spriteController:addTexture("boatImage/mainUi/activity/acsuperEquipOff.png")
	-- 	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	-- 	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
 --    	--活动消息还没推送过来，先用超级装备消息里的次数
 --    	acVo.costGoldCount = redEquipVoApi.redLotteryTimes[1]
 --    	acVo.costXiTuCount = redEquipVoApi.redLotteryTimes[2]

 --    	local costNumArr = {
	-- 		{
	-- 			acSuperEquipOffVoApi:getCostGold(),
	-- 			acSuperEquipOffVoApi:getCostGold2()
	-- 		},
	-- 		{
	-- 			acSuperEquipOffVoApi:getCostXiTu(),
	-- 			acSuperEquipOffVoApi:getCostXiTu2()
	-- 		}	
	-- 	}

 --    	local costNum = costNumArr[costType][numIndex]
 --    	local lineSp =CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
	-- 	lineSp:setAnchorPoint(ccp(0.5,0.5))
	-- 	cell:addChild(lineSp)
		
	-- 	local csotStr = costNum
	-- 	if costType==2 then
	-- 		csotStr = FormatNumber(costNum)
	-- 	end
	-- 	local costLab2 = GetTTFLabel(csotStr,G_t11)
	-- 	costLab2:setAnchorPoint(ccp(0,0.5))
	-- 	cell:addChild(costLab2)
	-- 	--整体价格居中位置
	-- 	local totalW = iconSp:getContentSize().width + costLab:getContentSize().width + costLab2:getContentSize().width + 10
	-- 	local leftx = 162*0.5 - totalW*0.5 - 30
	-- 	local hasNum = playerVoApi:getGems()
	-- 	if isGold==false then
	-- 		hasNum = playerVoApi:getGold()
	-- 	end
			
	-- 	if hasNum < costNum then
	-- 		costLab2:setColor(G_notOwnedColor)
	-- 	else
	-- 		costLab2:setColor(G_attributeColor)
	-- 	end
	-- 	--打折线和打折后价格是否隐藏
	-- 	costLab2:setVisible(true)
	-- 	lineSp:setVisible(true)
	-- 	--原价位置
	-- 	costLab:setPosition(ccp(px + leftx, py))
	-- 	iconSp:setPosition(ccp(costLab:getPositionX() - iconSp:getContentSize().width - 5, py))
	-- 	--打折后价格位置
	-- 	local posx = costLab:getPositionX() + costLab:getContentSize().width + 10
	-- 	costLab2:setPosition(ccp(posx, costLab:getPositionY()))
	-- 	--原价颜色
	-- 	costLab:setColor(G_ColorWhite)
	-- 	--打折线位置
	-- 	lineSp:setPosition(ccp(costLab:getPositionX()+costLab:getContentSize().width*0.5, costLab:getPositionY()))
	-- else
		--还原为活动未开启状态
		if costLab2 ~= nil then
			costLab2:setVisible(false)
			lineSp:setVisible(false)
		end
		iconSp:setPosition(ccp(px-iconSp:getContentSize().width, py))
		costLab:setPosition(ccp(px, py))
	-- end？
end

function superEquipGetDialogTab2:tick()
	if self.getTimeTick then
		self.getTimeTick = self.getTimeTick + 1
		if self.getTimeTick > 11 then
			self:disposeRewardLayer()
		end
	end
end

--抽取一次后刷新显示
function superEquipGetDialogTab2:update()
    for index=1,2 do
    	local contentBg = tolua.cast(self.bgLayer:getChildByTag(150 + index),"CCSprite")
	    for i=1,2 do
     		local lb=tolua.cast(contentBg:getChildByTag(index * 10 + i),"CCLabelTTF")
			if(lb)then
				local cost = redEquipVoApi:getEquipCost(index,i)-- 获取当前使用稀土/钻石第i次抽取的消耗
				
				if index == 1 then
					lb:setString(cost)
                    if playerVoApi:getGems() < cost then
						lb:setColor(G_notOwnedColor)
					else
						lb:setColor(G_attributeColor)
					end

					if i == 1 and self.freeFlag == 1 and cost > 0 then
						self.freeFlag = 0
                        G_removeFlicker(self.freeBtnItem)
						local btnLb = tolua.cast(self.freeBtnItem:getChildByTag(6),"CCLabelTTF")
					    if btnLb then
					    	if base.harmonyversion == 1 then
						    	btnLb:setString(getlocal("harmony_equiplabBuy",{self.numCfg[index][i]}))
						    else
						    	btnLb:setString(getlocal("redEquip_getBtnLb",{self.numCfg[index][i]}))
				            end
				            btnLb:setColor(G_ColorWhite)
					    end
					    self.freeIcon:setVisible(true)
						self.freeCost:setVisible(true)
						self.labV[1] = true
					end
                else
                	lb:setString(FormatNumber(cost))
					if playerVoApi:getGold() < cost then
						lb:setColor(G_notOwnedColor)
					else
						lb:setColor(G_attributeColor)
					end
                     
                    if i == 1 and self.freeFlagxitu == 1 and cost > 0 then
                        self.freeFlagxitu = 0
                        G_removeFlicker(self.freeBtnItemxitu)
						local btnLb = tolua.cast(self.freeBtnItemxitu:getChildByTag(6),"CCLabelTTF")
					    if btnLb then
					    	if base.harmonyversion == 1 then
						    	btnLb:setString(getlocal("harmony_redEquipBuy",{self.numCfg[index][i]}))
						    else
						    	btnLb:setString(getlocal("redEquip_getBtnLb",{self.numCfg[index][i]}))
				            end
				            btnLb:setColor(G_ColorWhite)
					    end
					    self.freeIconxitu:setVisible(true)
						self.freeCostxitu:setVisible(true)
						self.labV[3] = true
					end
					 
				end
			end
			lb = nil
     	end
    end
    -- self:showAcCost()
end

-- function superEquipGetDialogTab2:showAcCost()
-- 	-- require "luascript/script/config/gameconfig/superEquipCfg"
-- 	local acVo = activityVoApi:getActivityVo("superEquipOff")
-- 	if acVo and activityVoApi:isStart(acVo) then
-- 		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
-- 		CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
-- 		spriteController:addPlist("boatImage/mainUi/activity/acsuperEquipOff.plist")
--     	spriteController:addTexture("boatImage/mainUi/activity/acsuperEquipOff.png")
-- 		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
-- 		CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
--     	--活动消息还没推送过来，先用超级装备消息里的次数
--     	acVo.costGoldCount = redEquipVoApi:getLotteryTimes()[1]
--     	acVo.costXiTuCount = redEquipVoApi:getLotteryTimes()[2]
-- 		local costNumArr = {
-- 			acSuperEquipOffVoApi:getCostGold(),
-- 			acSuperEquipOffVoApi:getCostGold2(),
-- 			acSuperEquipOffVoApi:getCostXiTu(),
-- 			acSuperEquipOffVoApi:getCostXiTu2()
-- 		}
-- 		playerVoApi:getGems()
-- 		for i=1,4 do
-- 			--打折线
-- 			if self.lineSpArr[i] == nil then
-- 				local lineSp =CCSprite:createWithSpriteFrameName("acsuperEquipOff_line.png")
-- 				lineSp:setAnchorPoint(ccp(0.5,0.5))
-- 				self.bgLayer:addChild(lineSp)
-- 				self.lineSpArr[i] = lineSp
-- 			end

-- 			--打折后价格
-- 			local costNum = costNumArr[i]
-- 			if self.cost2LabArr[i] == nil then
-- 				self.cost2LabArr[i]=GetTTFLabel("",G_t11)
-- 				local aclab = self.cost2LabArr[i]
-- 				aclab:setAnchorPoint(ccp(0,0.5))
-- 				self.bgLayer:addChild(aclab)
-- 			end
			
-- 			self.cost2LabArr[i]:setString(FormatNumber(costNum))
-- 			if i==1 or i==2 then
-- 				self.cost2LabArr[i]:setString(costNum)
-- 			end
-- 			--整体价格居中位置
-- 			local totalW = self.iconArr[i]:getContentSize().width + self.costLabArr[i]:getContentSize().width + self.cost2LabArr[i]:getContentSize().width + 10
-- 			local leftx = 162*0.5 - totalW*0.5 - 30
-- 			local aclab = self.cost2LabArr[i]
-- 			local hasNum = playerVoApi:getGems()
-- 			if i==3 or i==4 then
-- 				hasNum = playerVoApi:getGold()
-- 			end
-- 			if hasNum < costNum then
-- 				aclab:setColor(G_ColorRed)
-- 			else
-- 				aclab:setColor(G_ColorGreenNew)
-- 			end
-- 			--打折线和打折后价格是否隐藏
-- 			aclab:setVisible(self.labV[i])
-- 			self.lineSpArr[i]:setVisible(self.labV[i])
-- 			--原价位置
-- 			self.costLabArr[i]:setPosition(ccp(self.posxArr[i] + leftx,self.posyArr[i]))
-- 			self.iconArr[i]:setPosition(ccp(self.costLabArr[i]:getPositionX() - self.iconArr[i]:getContentSize().width - 5,self.posyArr[i]))
-- 			--打折后价格位置
-- 			local posx = self.costLabArr[i]:getPositionX() + self.costLabArr[i]:getContentSize().width + 10
-- 			aclab:setPosition(ccp(posx, self.costLabArr[i]:getPositionY()))
-- 			--原价颜色
-- 			self.costLabArr[i]:setColor(G_ColorWhite)
-- 			--打折线位置
-- 			self.lineSpArr[i]:setPosition(ccp(self.costLabArr[i]:getPositionX()+self.costLabArr[i]:getContentSize().width*0.5, self.costLabArr[i]:getPositionY()))
-- 		end
-- 	else
-- 		--还原为活动未开启状态
-- 		for i=1,4 do
-- 			if self.cost2LabArr[i] ~= nil then
-- 				self.cost2LabArr[i]:setVisible(false)
-- 				self.lineSpArr[i]:setVisible(false)
-- 			end
-- 			self.iconArr[i]:setPosition(ccp(self.posxArr[i]-self.iconArr[i]:getContentSize().width,self.posyArr[i]))
-- 			self.costLabArr[i]:setPosition(ccp(self.posxArr[i],self.posyArr[i]))
-- 		end
-- 	end
-- end

function superEquipGetDialogTab2:clearChildLayer()
	if self.addParticleTb then
		for k,v in pairs(self.addParticleTb) do
			if v and v.parent then
	    		v:removeFromParentAndCleanup(true)
	    		v = nil
	    	end	
		end
		self.addParticleTb = nil
	end
    
    if self.childLayer then
		self.childLayer:removeAllChildrenWithCleanup(true)
		self.childLayer:removeFromParentAndCleanup(true)
		self.childLayer = nil
	end
end

function superEquipGetDialogTab2:disposeRewardLayer()
	-- CCTextureCache:sharedTextureCache():removeTextureForKey("scene/lodingxin.jpg")
	CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/superEquipGetBigBg.jpg")
	
	if self.addParticleTb then
		for k,v in pairs(self.addParticleTb) do
			if v and v.parent then
	    		v:removeFromParentAndCleanup(true)
	    		v = nil
	    	end	
		end
		self.addParticleTb = nil
	end
    
    if self.childLayer then
		self.childLayer:removeAllChildrenWithCleanup(true)
		self.childLayer:removeFromParentAndCleanup(true)
		self.childLayer = nil
	end
    
    if self.rewardLayer then
		self.rewardLayer:removeAllChildrenWithCleanup(true)                   
		self.rewardLayer:removeFromParentAndCleanup(true)
		self.rewardLayer = nil
	end

	self.getTimeTick = nil
end

function superEquipGetDialogTab2:dispose()
	self:disposeRewardLayer()
	-- CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/superEquip_get_bgBlue.jpg")
	-- CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/superEquip_get_bgRed.jpg")
	self.numCfg = nil
	self.freeFlag = nil
	self.freeFlagxitu = nil
	self.freeBtnItem = nil
	self.freeBtnItemxitu = nil
	self.lastGetType = nil--上一次抽取的消费方式
	self.lastGetIndex= nil--上一次抽取的index
	self.jiange=nil

	spriteController:removePlist("public/alienStone/alienStoneImage.plist")
    spriteController:removeTexture("public/alienStone/alienStoneImage.pvr.ccz")
end
