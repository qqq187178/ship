-- 负熵属性
entropyAttSD=newSmallDialog:new()

function entropyAttSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function entropyAttSD:initOtherParams(params)
    if params.shipType then
        self.shipType = params.shipType
    end
end

function entropyAttSD:initContent()
	self.lbXTb = {95, 250, 365, 478}
	-- title
	local titleBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-50), "entropy_attTitleBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth-15, 30), {anchorCcp=ccp(0.5, 1), childNum=1})
	local lbY = G_getPy(titleBg) - G_getH(titleBg)/2
	-- 负熵值 属性 加成值 激活状态
	local titleTb = {getlocal("entropy_lb_value"), getlocal("newhero_hero_detail"), getlocal("warAirShip_lb_talentTitle_s6_3"), getlocal("state")}
	for k, v in pairs(titleTb) do
		G_addLb(self.bgLayer, ccp(self.lbXTb[k], lbY), titleTb[k], 18, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255, 255, 255)})
	end

	self.attData = {}
	-- tv
	local tvY = 25
    local tvH = G_getPy(titleBg)-G_getH(titleBg)-5-tvY

	local cfgIndex = entropyVoApi:getUpgradeCostIndex(self.shipType)
	self.lv = entropyVoApi:getNodeLv(cfgIndex)
    self.attList = entropyVoApi:getLvCfg(self.shipType) -- 任务数据

    self.cellHeight = 46
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0, tvY), self.layerNum, CCSizeMake(self.dialogWidth, tvH), callFun, callFun2, self.cellHeight, #self.attList, {childNum = 3})
end

function entropyAttSD:tvHandler(cell,idx,cellH)
	local index = idx + 1
    local attInfo=self.attList[index]
	local curEntropy = entropyVoApi:getEntropyValue()

	local cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHeight), "entropy_attBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth-15, 46), {anchorCcp=ccp(0.5, 1), childNum=1})
	cellBg:setOpacity(index%2 == 0 and 0 or 255)

	-- 负熵值
	local isGray = self.lv < index or curEntropy < attInfo.et
	local eIcon = G_addSp(cell, ccp(self.lbXTb[1]-15, self.cellHeight/2), "entropy_expIcon.png", {isGray=curEntropy < attInfo.et, anchorCcp=ccp(0.5, 0.5), childNum=1, scale=0.3})
	G_addLb(cell, ccp(self.lbXTb[1] + 5, G_getPy(eIcon)), attInfo.et, 18, {anchorCcp=ccp(0,0.5), fColor=ccc3(249, 169, 98)})

	-- 属性
	local attName = ""
	local attValue = 0
    local desc = getlocal("ship_name"..self.shipType).." "
    if self.shipType == 0 then
        desc = getlocal("shipType_all").." "
    end

	local attKey
	if attInfo.attr then
		for k, v in pairs(attInfo.attr) do
			attName, attValue = G_formatOneAtt(k, v, true)
            if k == "first" or k == "anitfirst" then
                desc = ""
            end
		end
	elseif attInfo.defM then
        desc = ""
		attName = getlocal("entropy_defM", {getlocal("mecha_upgrade_attackType"..attInfo.defM[1])})
		attValue = getlocal("ac_ghost_lb3", {attInfo.defM[2]*100})
	end

	G_addWrapLb(cell, ccp(self.lbXTb[2], G_getPy(eIcon)), desc..attName, G_getLS(18,16), 160, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor = isGray and ccc3(118, 125, 136) or ccc3(255, 255, 255)})

	-- 属性值
	G_addLb(cell, ccp(self.lbXTb[3], G_getPy(eIcon)), attValue, 18, {anchorCcp=ccp(0.5, 0.5), fColor = isGray and ccc3(118, 125, 136) or ccc3(255, 255, 255)})

	-- 解锁状态
	local descStr = getlocal("not_activated")
	local lbColor = ccc3(118, 125, 135)
	if curEntropy >= attInfo.et then
		if self.lv >= index then
			lbColor = G_ColorGreenNew
			descStr = getlocal("tenderTech_buff_lock")
		else
			descStr = getlocal("entropy_activeState_desc", {index})
		end
	end
	G_addWrapLb(cell, ccp(self.lbXTb[4], G_getPy(eIcon)), descStr, G_getLS(18,16), 120, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor = lbColor})
end