--月度礼包
--USE_PRINT_R = 1
ydlbSmallDialog=smallDialog:new()

function ydlbSmallDialog:new()
	require "luascript/script/config/gameconfig/ydlbCfg"
	require "luascript/script/game/gamemodel/ydlb/ydlbVoApi"
	require "luascript/script/config/gameconfig/allianceGiftCfg"
	G_ap("public/acYdlb/acYdlb")
	G_ap("public/allianceGiftImages/allianceGiftImages")

	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
	nc.sData = {}
	return nc
end

function ydlbSmallDialog:init(layerNum)
	
	base:addNeedRefresh(self)
	self.layerNum=layerNum
	local function nilFunc()
	end
	local dialogBg = LuaCCSprite:createWithSpriteFrameName("ac_ydlb_bg.png",nilFunc)
	self.bgLayer=dialogBg
	self:show()
	G_addWrapLb(dialogBg, ccp(G_getW(dialogBg)/2-3,20), getlocal("ac_zzjx_lb3"), G_getLS(20,14), 500, {anchorCcp=ccp(0.5,0),lbType="center"})

	local itemBg=LuaCCScale9Sprite:createWithSpriteFrameName("ac_ydlb_iconBg.png",CCRect(5, 5, 2, 2),nilFunc)
    itemBg:setAnchorPoint(ccp(0.5,0))
    itemBg:setContentSize(CCSizeMake(500,130))
    itemBg:setPosition(ccp(G_getW(dialogBg)/2-3,150))
    dialogBg:addChild(itemBg, 1)
	self.itemBg = itemBg
	local textBg = G_addSp(itemBg, ccp(G_getW(itemBg)/2,G_getH(itemBg)+5), "ac_ydlb_titleBg.png", {anchorCcp=ccp(0.5,0)})
	G_addLb(textBg, ccp(G_getW(textBg)/2,G_getH(textBg)/2), getlocal("ac_ydlb_lb1"), G_getLS(20,14), {anchorCcp=ccp(0.5,0.5)})

	local textBg = G_addSp(textBg, ccp(G_getW(textBg)/2,G_getH(textBg)+5), "ac_ydlb_textBg.png", {anchorCcp=ccp(0,0)})
	G_addWrapLb(textBg, ccp(G_getW(textBg)/2,G_getH(textBg)/2), getlocal("ac_ydlb_lb2"), G_getLS(40,20), 260, {anchorCcp=ccp(0.5,0.5),lbType="center"})

	self.dialogLayer=CCLayer:create()
	self.dialogLayer:addChild(self.bgLayer,2)
	self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
	self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
	local function close()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local touchDialogBg = G_addSp_noPlist(self.dialogLayer, "public/acYdlb/ac_ydlb_aBg.jpg", ccp(0,0), {anchorCcp=ccp(0.5,0.5), childNum=1,layerNum=self.layerNum,touchNum=1,callFun=close,scale=1.5})
	sceneGame:addChild(self.dialogLayer,layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))

	if self.sData.showIdx then
		self:showItem(self.sData.showIdx)
	else
		self:close()
	end
	

	return self.dialogLayer
end

function ydlbSmallDialog:updateSdata(data,type,cB)
	self.sData.cfg = ydlbCfg["cfg"..ydlbVoApi:getVersion()]
	if data and data.ydlb.info.showId then
		self.sData.showIdx = data.ydlb.info.showId
	end

	if data and data.ydlb.info.deadline then
		self.sData.deadline = data.ydlb.info.deadline
	end

	if data and data.ydlb.info.chargeFlag then
		self.sData.chargeFlag = data.ydlb.info.chargeFlag
	end

	if data and data.ydlb.info.getFlag then
		self.sData.getFlag = data.ydlb.info.getFlag
	end

	if data and data.allianceBoxLv then
		self.sData.allianceBoxLv = data.allianceBoxLv
		if self.sData.allianceBoxLv>allianceGiftCfg.maxLv then
			self.sData.allianceBoxLv=allianceGiftCfg.maxLv
		end
	end
	

	if type and type == 1 then
		self:showItem(3)--改成根据后端数据
	elseif type and type == 2 then
		if cB then
			cB()
		end
	end
end

--需要后端数据才能显示的内容
function ydlbSmallDialog:showItem(idx)
	local cfg = self.sData.cfg

	--返利百分比
	local numX = 0
	local rate = tostring(cfg.chooseList[idx].rate*100)
	for i = 1, #rate, 1 do
		local numPic = G_addSp(self.itemBg, ccp(numX,G_getH(self.itemBg)+25), "ac_ydlb_"..string.sub(rate,i,i)..".png",{childNum=2})
		numX = numX + G_getW(numPic) - 20
	end
	G_addSp(self.itemBg, ccp(numX,G_getH(self.itemBg)+52), "ac_ydlb_glow.png",{childNum=1})
	G_addSp(self.itemBg, ccp(numX,G_getH(self.itemBg)+25), "ac_ydlb_per.png",{childNum=2})
	--道具
	local rewardTb = FormatItem(cfg.chooseList[idx].r,nil,true)
	self.itemNode = CCNode:create()
    self.itemNode:setPosition(0,0)
    self.itemBg:addChild(self.itemNode,9)

	local sx = 10
	local itemW = 80
	local itemSpace = 10
	for k, v in pairs(rewardTb) do
		if v.type == "allianceGift" then
			--G_addSp(self.itemNode, ccp(sx+(k-1)*(itemW+itemSpace),0), "ac_ydlb_aBoxBgN.jpg",{childNum=1,anchorCcp=ccp(0.5,0.5),scale=0.8})
			G_addItem(self.itemNode, self.layerNum, ccp(sx+(k-1)*(itemW+itemSpace),0), itemW, v, {anchorCcp=ccp(0.5,0.5),isShowNum=true,childNum=2,boxLv=self.sData.allianceBoxLv})
			--G_getItemIcon(v,itemW,true,self.layerNum,callback,self.itemNode,addDesc,isHuoxianmingjianggai,callbackParm,isshowNum,iconBgSize,numFontSize,isHideInfoPanelNum,numFormat,isNoBg,isHideHasNum,{boxLv=self.sData.allianceBoxLv})
		else
			G_addItem(self.itemNode, self.layerNum, ccp(sx+(k-1)*(itemW+itemSpace),0), itemW, v, {anchorCcp=ccp(0.5,0.5),isShowNum=true})
		end
	end
	self.itemNode:setPosition(ccp((G_getW(self.itemBg)-itemW*#rewardTb+itemSpace)/2,G_getH(self.itemBg)/2))

	--倒数
	self.cdLb=GetTTFLabelWrap("",G_getLS(20,14),CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.cdLb:setAnchorPoint(ccp(0.5,1))
    self.cdLb:setPosition(G_getW(self.itemBg)/2,G_getH(self.itemBg))
    self.itemBg:addChild(self.cdLb)
    self.cdLb:setColor(G_ownedColor)
	--vip点
	local vipPic = G_addSp(self.itemBg, ccp(383,-80), "vipPoint.png",{scale=0.5})
	G_addLb(self.itemBg, ccp(383+G_getW(vipPic)/2,-55), cfg.vip, 20)
	--按钮
	local function btn1()
		if self.sData.chargeFlag == 0 then
			if G_curPlatName()=="0" then
				------- 直购测试接口 --------
				local function realSwitchSubTab(fn,data)
					local ret,sData=base:checkServerData(data)
					if ret==true and sData.data.ydlb then
						self:close()
					end
				end
				----- 直购测试接口 --------
			else
				local parStr=(zgmatchCfg.ydlb+cfg.giftCN-1).."_1"
				if G_isZhCN() == false then
					parStr=(zgmatchCfg.ydlb+cfg.giftGRE-1).."_1"
					G_goZeroPay(cfg.giftGRE,parStr,self.layerNum)
					self:close()
				else
					vipVoApi:gotoRecharge_forZeroPay(cfg.giftCN, parStr)
					self:close()
				end
			end
		else
			self.ydlbBtn:setEnabled(false)
			local function realSwitchSubTab(fn,data)
				local ret,sData=base:checkServerData(data)
				if ret==true and sData.data.ydlb.rewards then
					FormatItem2(sData.data.ydlb.rewards,true,true)
					ydlbVoApi:setRewardState(0)
					self:close()
				end
			end
			socketHelper:ydlb_getReward(realSwitchSubTab)
		end
	end
	local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
    local moneyNum=RMBTb[cfg.giftCN].rmb
    local payCfg=G_getPayCfg("platCfgStoreCfg")
	local mType=payCfg.moneyType[GetMoneyName()]
	if G_isZhCN() == false then
		moneyNum=G_getMoney_new(cfg.giftGRE)
	end

	local btnStr = moneyNum..mType
	local btnEnable = true
	if self.sData.chargeFlag ~= 0 then
		btnStr = getlocal("daily_scene_get")
	end
	if self.sData.getFlag ~= 0 then
		btnStr = getlocal("activity_hadReward")
		btnEnable = false
	end
	self.ydlbBtn = G_addBtn(self.itemBg, self.layerNum, ccp(G_getW(self.itemBg)/2,-55), btnStr, "ac_ydlb_cBtn.png", "ac_ydlb_cBtnDown.png", btn1, {anchorCcp=ccp(0.5,0.5),enabled=btnEnable})

	
end

function ydlbSmallDialog:tick()
	if self.cdLb and self.sData.deadline then
		self.cdLb:setString(G_getCountdownTimeStr(self.sData.deadline - base.serverTime))
		if self.sData.deadline < base.serverTime then
			ydlbVoApi:setRewardState(0)
			self:close()
		end
	end
end

function ydlbSmallDialog:checkIsOpen()
	if self.sData.deadline and (base.serverTime < self.sData.deadline) then
		return true
	end
	return false
end

function ydlbSmallDialog:dispose()
	self.cdLb = nil
	self.sData = nil
	self = nil

	base:removeFromNeedRefresh(self)
	G_rj("public/acYdlb/ac_ydlb_aBg.jpg")
	G_rp("public/acYdlb/acYdlb")
	G_rp("public/allianceGiftImages/allianceGiftImages")
end