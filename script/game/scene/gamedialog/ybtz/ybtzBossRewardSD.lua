-- 佣兵挑战 boss击杀后团员获得的奖励
ybtzBossRewardSD=newSmallDialog:new()

function ybtzBossRewardSD:new(bGrade, rInfo)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.bossGrade = bGrade
	nc.rInfo = rInfo

	return nc
end

function ybtzBossRewardSD:disposeOther()
end

function ybtzBossRewardSD:initContent()
	-- 军团人数
	local numBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-65), "ybtz_memberNumBg.png", CCRect(25, 14, 2, 2), CCSizeMake(self.dialogWidth-15, 30), {anchorCcp=ccp(0.5, 0.5), childNum=0})
	local memebersNumLb = G_addWrapLb(numBg, getCenterPoint(numBg), getlocal("ybtz_lb_num", {#self.rInfo}), G_getLS(20,16), G_getW(numBg)-20, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
	-- tv
	self.cellHeight = 123
	local tvY = 25
	local tvH = self.dialogHeight - 85 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth, tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv,2)

	-- 没数据的提示
	local fontSize = G_getLS(20,18)
    local noDataLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, tvY + tvH/2), getlocal("serverWarLocal_noData"), fontSize, {anchorCcp=ccp(0.5, 0.5)})
    noDataLb:setVisible(#self.rInfo <= 0)

    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.dialogHeight - 50), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function ybtzBossRewardSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.rInfo
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.dialogWidth, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1

		local cellInfo = self.rInfo[cellIdx]
		local mUid = cellInfo[1]
		local selfUid = playerVoApi:getUid()
		local isSelf = G_checkIsSameString(selfUid, mUid)

		local backSprite = G_addSp(cell, ccp(self.dialogWidth/2, self.cellHeight), "ybtz_rBg"..(isSelf == true and 1 or 2)..".png", {anchorCcp=ccp(0.5,1), childNum=0})
		local bgH = G_getH(backSprite)
		local bgW = G_getW(backSprite)
        -- 头像
        if cellInfo[2] and next(cellInfo[2]) then
            local pTb = cellInfo[2]
            local params = {}
            params.posX = 53
            params.posY = bgH/2
            params.headWidth = 95
            params.parent = backSprite

            params.pic = pTb[1] or 1
            params.add = pTb[2] or ""
            params.border = pTb[3] or ""

            G_addPhotoCommon(params, true, 2)
        end


        -- 玩家名字
		local nameLbX = 115
        local nameLb = G_addWrapLb(backSprite, ccp(nameLbX, bgH-15), cellInfo[1], G_getLS(20, 18), 300, {anchorCcp=ccp(0, 1), lbType="left", childNum=2})
    
		-- 获得奖励
        local rData = cellInfo[4]
        if rData and next(rData) then
            local rTb = {}
            local iconSpaceX = 7
            local iconW = 60
            local iconBeginX = nameLbX + iconW/2

            for k, v in pairs(rData) do
                local temp = FormatItem(v)
                for kk, vv in pairs(temp) do
                    table.insert(rTb, vv)
                end
            end
    
            for k, v in pairs(rTb) do
                local iconX = iconBeginX + (k-1)*(iconSpaceX+iconW)
                G_addItem(backSprite, self.layerNum, ccp(iconX, 7+iconW/2), iconW, v, {anchorCcp = ccp(0.5,0.5),isShowNum=true,touchNum=2,showFdj=true,layerNum=self.layerNum})
            end
            
        else -- 领过了或者伤害不够
            local bCfg = ybtzVoApi:getBCfg(self.bossGrade)
            local minHurt = bCfg.min
            local hurtValue = cellInfo[3] or 0

            local lbStr = ""
            local lbColor = G_ColorRed
            if hurtValue >= minHurt then
                lbStr = getlocal("ybtz_lb_hasGot")
            else
                lbStr = getlocal("ybtz_lb_hurtNoEnough", {minHurt})
                lbColor = ccc3(244, 135, 57)
            end
            local decLb = G_addWrapLb(backSprite, ccp(nameLbX, 43), lbStr, G_getLS(20, 18), 300, {anchorCcp=ccp(0, 0.5), lbType="left", childNum=2, fColor=lbColor})
        end


        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end
