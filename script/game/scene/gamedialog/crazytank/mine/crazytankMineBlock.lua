--[[
	矿石
	
	土矿	岩矿	空地	镐1哥 镐2个 镐3个	
	银矿30	银矿50	银矿75	银矿100	
	金矿*10	金矿*20	钻头1个	炸弹1个
]]

local mineType = {}
	  mineType.soil = 1 --土
	  mineType.stone = 2 --岩矿
	  mineType.none = 3 --空地

	  mineType.pickaxe1 = 4 --镐1个
	  mineType.pickaxe2 = 5 --镐2个
	  mineType.pickaxe3 = 6 --镐3个

	  mineType.silver1 = 7 --银矿30		--舰队对应 p5  军令残料
	  mineType.silver2 = 8 --银矿50		--舰队对应 p5  军令残料
	  mineType.silver3 = 9 --银矿75		--舰队对应 p5  军令残料
	  mineType.silver4 = 10 --银矿100	--舰队对应 p5  军令残料
	  mineType.gold1 = 11 --金矿*10		--舰队对应 p3  普通浮标
	  mineType.gold2 = 12 --金矿*20		--舰队对应 p3  普通浮标
	  mineType.drill = 13 --钻头1个
	  mineType.bomb = 14 --炸弹1个	
	  mineType.diamond = 15 --钻石1个  --舰队对应 p6
	  mineType.gjfb = 16 -- 舰队新增 p4 高级浮标


local crazytankMineBlock = class("crazytankMineBlock", function()
	return CCNode:create()
end)

function crazytankMineBlock:ctor(_mineType, bloodNum, isLight)
	self.mineType = _mineType --类型
	self.bloodNum = bloodNum --血量
	self.isLight = isLight --是否亮
	self.addNum = nil
	self.blockSize = G_iphoneType_4 and 64.5 or 91
	self.blockScale = self.blockSize / 91

	if _mineType == mineType.soil then
		self.blockSp = G_addSp3(self, ccp(0, 0), "mining_block_soil.png", {anchorCcp = ccp(0.5, 0.5)})
	elseif _mineType == mineType.silver1 then
		self.addNum = 30

		self.rewardPic = "mining_block_silver1.png"
		self.blockSp = G_addSp3(self, ccp(0, 0), "mining_block_soil.png", {anchorCcp = ccp(0.5, 0.5)})
		G_addSp3(self.blockSp, getCenterPoint(self.blockSp), self.rewardPic, {anchorCcp = ccp(0.5, 0.5)})
		
		self.rewardLb = G_addLb(self, ccp( 40, 40), "+" .. self.addNum, G_getLS(22,20), 
                    {anchorCcp = ccp(1, 0.5), bold = true, fColor = G_ColorWhite })
		self.rewardIcon = G_addSp3(self, ccp( G_getPx(self.rewardLb) - G_getW(self.rewardLb) + 5, G_getPy(self.rewardLb) ), self.rewardPic, 
						{ scale = 0.4, anchorCcp = ccp(1, 0.5)})

	elseif _mineType == mineType.silver2 then
		self.addNum = 50
		self.rewardPic = "mining_block_silver2.png"
		self.blockSp = G_addSp3(self, ccp(0, 0), "mining_block_soil.png", {anchorCcp = ccp(0.5, 0.5)})
		G_addSp3(self.blockSp, getCenterPoint(self.blockSp), self.rewardPic, {anchorCcp = ccp(0.5, 0.5)})
		self.rewardLb = G_addLb(self, ccp( 40, 40), "+" .. self.addNum, G_getLS(22,20), 
                    {anchorCcp = ccp(1, 0.5), bold = true, fColor = G_ColorWhite })
		self.rewardIcon = G_addSp3(self, ccp( G_getPx(self.rewardLb) - G_getW(self.rewardLb) +5, G_getPy(self.rewardLb) ), self.rewardPic, 
						{scale = 0.4, anchorCcp = ccp(1, 0.5)})	
	elseif _mineType == mineType.silver3 then
		self.addNum = 75
		self.rewardPic = "mining_block_silver3.png"
		self.blockSp = G_addSp3(self, ccp(0, 0), "mining_block_soil.png", {anchorCcp = ccp(0.5, 0.5)})
		G_addSp3(self.blockSp, getCenterPoint(self.blockSp), self.rewardPic, {anchorCcp = ccp(0.5, 0.5)})
	
		self.rewardLb = G_addLb(self, ccp( 40, 40), "+" .. self.addNum, G_getLS(22,20), 
                    {anchorCcp = ccp(1, 0.5), bold = true, fColor = G_ColorWhite })
		self.rewardIcon = G_addSp3(self, ccp( G_getPx(self.rewardLb) - G_getW(self.rewardLb) +5, G_getPy(self.rewardLb) ), self.rewardPic, 
						{scale = 0.4, anchorCcp = ccp(1, 0.5)})	
		
	elseif _mineType == mineType.silver4 then
		self.addNum = 100
		self.rewardPic = "mining_block_silver4.png"
		self.blockSp = G_addSp3(self, ccp(0, 0), "mining_block_soil.png", {anchorCcp = ccp(0.5, 0.5)})
		G_addSp3(self.blockSp, getCenterPoint(self.blockSp), self.rewardPic, {anchorCcp = ccp(0.5, 0.5)})
	
		self.rewardLb = G_addLb(self, ccp( 40, 40), "+" .. self.addNum, G_getLS(22,20), 
                    {anchorCcp = ccp(1, 0.5), bold = true, fColor = G_ColorWhite })
		self.rewardIcon = G_addSp3(self, ccp( G_getPx(self.rewardLb) - G_getW(self.rewardLb) +5, G_getPy(self.rewardLb) ), self.rewardPic, 
						{scale = 0.4, anchorCcp = ccp(1, 0.5)})	
		
	elseif _mineType == mineType.gold1 then
		self.addNum = 10
		self.rewardPic = "mining_block_gold1.png"
		self.blockSp = G_addSp3(self, ccp(0, 0), "mining_block_soil.png", {anchorCcp = ccp(0.5, 0.5)})
		G_addSp3(self.blockSp, getCenterPoint(self.blockSp), self.rewardPic, {anchorCcp = ccp(0.5, 0.5)})
		self.rewardLb = G_addLb(self, ccp( 40, 40), "+" .. self.addNum, G_getLS(22,20), 
                    {anchorCcp = ccp(1, 0.5), bold = true, fColor = G_ColorWhite })
		self.rewardIcon = G_addSp3(self, ccp( G_getPx(self.rewardLb) - G_getW(self.rewardLb) +5, G_getPy(self.rewardLb) ), self.rewardPic, 
						{scale = 0.4, anchorCcp = ccp(1, 0.5)})	
		
	elseif _mineType == mineType.gold2 then
		self.addNum = 20
		self.rewardPic = "mining_block_gold2.png"
		self.blockSp = G_addSp3(self, ccp(0, 0), "mining_block_soil.png", {anchorCcp = ccp(0.5, 0.5)})
		G_addSp3(self.blockSp, getCenterPoint(self.blockSp), self.rewardPic, {anchorCcp = ccp(0.5, 0.5)})
		self.rewardLb = G_addLb(self, ccp( 40, 40), "+" .. self.addNum, G_getLS(22,20), 
                    {anchorCcp = ccp(1, 0.5), bold = true, fColor = G_ColorWhite })
		self.rewardIcon = G_addSp3(self, ccp( G_getPx(self.rewardLb) - G_getW(self.rewardLb) +5, G_getPy(self.rewardLb) ), self.rewardPic, 
						{scale = 0.4, anchorCcp = ccp(1, 0.5)})	
		
	elseif _mineType == mineType.stone then
		self.blockSp = G_addSp3(self, ccp(0, 0), "mining_block_stone.png", {anchorCcp = ccp(0.5, 0.5)})
			
		self.brokenSp = G_addSp3(self.blockSp, getCenterPoint(self.blockSp), "mining_stone_broken.png", {anchorCcp = ccp(0.5, 0.5)})

        AddProgramTimer(self.blockSp, ccp( G_getW(self.blockSp) * 0.5, 14), 10, nil, nil, "mining_bloodbg.png", "mining_blood_bar.png", 11)
        self.bloodBar = tolua.cast(self.blockSp:getChildByTag(10), "CCProgressTimer")
        self.bloodBarBg = tolua.cast(self.blockSp:getChildByTag(11), "CCSprite")
        local percent = self.bloodNum / 2 * 100
        self.bloodBar:setPercentage(percent)

        if self.bloodNum < 2 then
	        self.bloodBar:setVisible(true)
	        self.bloodBarBg:setVisible(true)
	        self.brokenSp:setVisible(true)
        else
	        self.bloodBar:setVisible(false)
	        self.bloodBarBg:setVisible(false)
	        self.brokenSp:setVisible(false)
        end
    elseif _mineType == mineType.drill then
    	self.addNum = 1
    	self.rewardPic = "commonPropIcon_crazytank_p36.png"
		self.blockSp = G_addSp3(self, ccp(0, 0), "mining_block_soil.png", {anchorCcp = ccp(0.5, 0.5)})
		G_addSp3(self.blockSp, getCenterPoint(self.blockSp), self.rewardPic, {anchorCcp = ccp(0.5, 0.5)})	
		self.rewardLb = G_addLb(self, ccp( 40, 40), "+" .. self.addNum, G_getLS(22,20), 
                    {anchorCcp = ccp(1, 0.5), bold = true, fColor = G_ColorWhite })
		self.rewardIcon = G_addSp3(self, ccp( G_getPx(self.rewardLb) - G_getW(self.rewardLb) +5, G_getPy(self.rewardLb) ), self.rewardPic, 
						{scale = 0.4, anchorCcp = ccp(1, 0.5)})	
		
    elseif _mineType == mineType.bomb then
    	self.addNum = 1
    	self.rewardPic = "commonPropIcon_crazytank_p35.png"
		self.blockSp = G_addSp3(self, ccp(0, 0), "mining_block_soil.png", {anchorCcp = ccp(0.5, 0.5)})
		G_addSp3(self.blockSp, getCenterPoint(self.blockSp), self.rewardPic, {anchorCcp = ccp(0.5, 0.5)})		

		self.rewardLb = G_addLb(self, ccp( 40, 40), "+" .. self.addNum , G_getLS(22,20), 
                    {anchorCcp = ccp(1, 0.5), bold = true, fColor = G_ColorWhite })
		self.rewardIcon = G_addSp3(self, ccp( G_getPx(self.rewardLb) - G_getW(self.rewardLb) +5, G_getPy(self.rewardLb) ), self.rewardPic, 
						{scale = 0.4, anchorCcp = ccp(1, 0.5)})	
		
	elseif _mineType == mineType.none then
		self.blockSp = CCNode:create()
		self.blockSp:setContentSize(CCSizeMake(self.blockSize, self.blockSize))
		self.blockSp:setAnchorPoint(ccp(0.5, 0.5))
		self:addChild(self.blockSp)
    elseif _mineType == mineType.pickaxe1 then
    	self.addNum = 1
    	self.rewardPic = "mining_block_pickaxe1.png"
		self.blockSp = G_addSp3(self, ccp(0, 0), "mining_block_soil.png", {anchorCcp = ccp(0.5, 0.5)})
		G_addSp3(self.blockSp, getCenterPoint(self.blockSp), self.rewardPic, {anchorCcp = ccp(0.5, 0.5)})	

		self.rewardLb = G_addLb(self, ccp( 40, 40), "+" .. self.addNum , G_getLS(22,20), 
                    {anchorCcp = ccp(1, 0.5), bold = true, fColor = G_ColorWhite })
		self.rewardIcon = G_addSp3(self, ccp( G_getPx(self.rewardLb) - G_getW(self.rewardLb) +5, G_getPy(self.rewardLb) ), self.rewardPic, 
						{scale = 0.4, anchorCcp = ccp(1, 0.5)})	
		
    elseif _mineType == mineType.pickaxe2 then
    	self.addNum = 2
    	self.rewardPic = "mining_block_pickaxe2.png"
		self.blockSp = G_addSp3(self, ccp(0, 0), "mining_block_soil.png", {anchorCcp = ccp(0.5, 0.5)})
		G_addSp3(self.blockSp, getCenterPoint(self.blockSp), self.rewardPic, {anchorCcp = ccp(0.5, 0.5)})	

		self.rewardLb = G_addLb(self, ccp( 40, 40), "+" .. self.addNum , G_getLS(22,20), 
                    {anchorCcp = ccp(1, 0.5), bold = true, fColor = G_ColorWhite })
		self.rewardIcon = G_addSp3(self, ccp( G_getPx(self.rewardLb) - G_getW(self.rewardLb) +5, G_getPy(self.rewardLb) ), self.rewardPic, 
						{scale = 0.4, anchorCcp = ccp(1, 0.5)})	
		
    elseif _mineType == mineType.pickaxe3 then
    	self.addNum = 3
    	self.rewardPic = "mining_block_pickaxe3.png"
		self.blockSp = G_addSp3(self, ccp(0, 0), "mining_block_soil.png", {anchorCcp = ccp(0.5, 0.5)})
		G_addSp3(self.blockSp, getCenterPoint(self.blockSp), self.rewardPic, {anchorCcp = ccp(0.5, 0.5)})	

		self.rewardLb = G_addLb(self, ccp( 40, 40), "+" .. self.addNum, G_getLS(22,20), 
                    {anchorCcp = ccp(1, 0.5), bold = true, fColor = G_ColorWhite })
		self.rewardIcon = G_addSp3(self, ccp( G_getPx(self.rewardLb) - G_getW(self.rewardLb) +5, G_getPy(self.rewardLb) ), self.rewardPic, 
						{scale = 0.4, anchorCcp = ccp(1, 0.5)})	
    elseif _mineType == mineType.diamond then 
    	self.addNum = 10
    	self.rewardPic = "mining_block_diamond.png"
		self.blockSp = G_addSp3(self, ccp(0, 0), "mining_block_soil.png", {anchorCcp = ccp(0.5, 0.5)})
		G_addSp3(self.blockSp, getCenterPoint(self.blockSp), self.rewardPic, {anchorCcp = ccp(0.5, 0.5)})	

		self.rewardLb = G_addLb(self, ccp( 40, 40), "+" .. self.addNum, G_getLS(22,20), 
                    {anchorCcp = ccp(1, 0.5), bold = true, fColor = G_ColorWhite })
		self.rewardIcon = G_addSp3(self, ccp( G_getPx(self.rewardLb) - G_getW(self.rewardLb) +5, G_getPy(self.rewardLb) ), self.rewardPic, 
						{scale = 0.4, anchorCcp = ccp(1, 0.5)})	
	elseif _mineType == mineType.gjfb then  --新增类型 16
		self.addNum = 1
		self.rewardPic = "mining_block_type16.png"
		self.blockSp = G_addSp3(self, ccp(0, 0), "mining_block_soil.png", {anchorCcp = ccp(0.5, 0.5)})
		G_addSp3(self.blockSp, getCenterPoint(self.blockSp), self.rewardPic, {anchorCcp = ccp(0.5, 0.5)})	

		self.rewardLb = G_addLb(self, ccp( 40, 40), "+" .. self.addNum, G_getLS(22,20), 
					{anchorCcp = ccp(1, 0.5), bold = true, fColor = G_ColorWhite })
		self.rewardIcon = G_addSp3(self, ccp( G_getPx(self.rewardLb) - G_getW(self.rewardLb) +5, G_getPy(self.rewardLb) ), self.rewardPic, 
						{scale = 0.4, anchorCcp = ccp(1, 0.5)})	
    end

    if _mineType ~= mineType.none and self.blockSp then
    	self.blockSp:setScale(self.blockSize / G_getW(self.blockSp))
    end

	if not self.isLight then --暗
	    self.maskSp = G_addScale9Sp2(self.blockSp, getCenterPoint(self.blockSp) , 
	    				"comBlackMask.png", CCRect(3, 3, 1, 1), 
	    				CCSizeMake( G_getW(self.blockSp) , G_getH(self.blockSp)),
	                	{anchorCcp=ccp(0.5, 0.5), opacity = 150} )

	end

	self.greenSp = G_addSp3(self, ccp(0, 0), "mining_green.png", { anchorCcp = ccp(0.5, 0.5), scale = self.blockScale})
	self.greenSp:setVisible(false)

	self.redSp = G_addSp3(self, ccp(0, 0), "mining_red.png", {anchorCcp = ccp(0.5, 0.5), scale = self.blockScale})
	self.redSp:setVisible(false)

	if self.rewardLb then
		self.rewardLb:setVisible(false)
		self.rewardIcon:setVisible(false)
	end
end

--显示绿色
function crazytankMineBlock:showGreen()
	self.greenSp:setVisible(true)
end
--隐藏绿色
function crazytankMineBlock:hideGreen()
	self.greenSp:setVisible(false)
end

--显示红色
function crazytankMineBlock:showRed()
	self.redSp:setVisible(true)
end
--隐藏红色
function crazytankMineBlock:hideRed()
	self.redSp:setVisible(false)
end

--ii.锄头：明处的砖块 是否可以使用
function crazytankMineBlock:isUsePickaxe()
	if self.mineType ~= mineType.none and self.isLight then
		return true
	end
	return false
end


--i.电钻、炸弹：明处的空地 是否可以使用
function crazytankMineBlock:isUseDrillOrBomb()
	if self.mineType == mineType.none and self.isLight then
		return true
	end
	return false
end

function crazytankMineBlock:getBrokenType()
	local breakType = nil
	if self.mineType == mineType.none then
		breakType = 0 --空地没动画
	elseif self.mineType == mineType.stone then
		breakType = 1 --岩石
	else
		breakType = 2 --土
	end 
	return breakType
end

--减血
function crazytankMineBlock:bloodLoss( hurt )
	hurt = hurt or 1
	self.bloodNum = self.bloodNum - hurt

	if self.mineType == mineType.stone then
		if self.bloodNum > 0 and self.bloodNum < 2 then
	        self.bloodBar:setVisible(true)
	        self.bloodBarBg:setVisible(true)
	        self.brokenSp:setVisible(true)
		end
	end
	return self.bloodNum
end

--是否消失？
function crazytankMineBlock:isDie()
	if self.bloodNum <= 0 then
		self.blockSp:setVisible(false)

		-- self:rewardAction()
	end
end

--给奖励动画
function crazytankMineBlock:rewardAction()
	if self.rewardLb then
		local addNum = self.addNum

		local buff = crazytankMineVoApi:getStoneAdd()
		if self.mineType == mineType.silver1 or self.mineType == mineType.silver2 
			or self.mineType == mineType.silver3 or self.mineType == mineType.silver4 then
				if buff["sd"] then
					addNum = math.ceil(addNum * (1 + buff["sd"]))
				end
		elseif self.mineType == mineType.gold1 or self.mineType == mineType.gold2 then
			if buff["gd"] then
				addNum = math.ceil(addNum * (1 + buff["gd"]))
			end
		elseif self.mineType == mineType.diamond then
			if buff["zd"] then
				addNum = math.ceil(addNum * (1 + buff["zd"]))
			end			
		end		

		local str = "+" .. tostring(addNum)
		local parent = self:getParent()
		local lbPosWorld = self.rewardLb:getParent():convertToWorldSpace(ccp(self.rewardLb:getPosition()))
		local lbPos = parent:convertToNodeSpace(lbPosWorld)

		local iconPosWorld = self.rewardIcon:getParent():convertToWorldSpace(ccp(self.rewardIcon:getPosition()))
		local iconPos = parent:convertToNodeSpace(iconPosWorld)
		local rewardLb = G_addLb(parent, lbPos, str, G_getLS(22,20), 
                    {zorder = 101, anchorCcp = ccp(1, 0.5), bold = true, fColor = G_ColorWhite })
		local rewardIcon = G_addSp3(parent, iconPos, self.rewardPic, 
						{zorder = 101, scale = 0.4, anchorCcp = ccp(1, 0.5)})	


		local arr = CCArray:create()
	    arr:addObject(CCFadeTo:create(2, 0))
        arr:addObject(CCCallFunc:create(function()
        	rewardLb:removeFromParentAndCleanup(true)
        end))			    
	    rewardLb:runAction(CCSequence:create(arr))

		--渐隐动画
		local arr2 = CCArray:create()
	    arr2:addObject(CCFadeTo:create(2, 0))
        arr2:addObject(CCCallFunc:create(function()
        	rewardIcon:removeFromParentAndCleanup(true)
        end))			    
	    rewardIcon:runAction(CCSequence:create(arr2))
	end
end

function crazytankMineBlock:setLight()
	if self.maskSp then
		self.maskSp:setVisible(false)
	end
end

return crazytankMineBlock