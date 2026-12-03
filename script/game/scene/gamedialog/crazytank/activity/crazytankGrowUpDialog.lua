--[[
	成长礼包
]]

local crazytankGrowUpDialog = class("crazytankGrowUpDialog", smallDialog:new() )

function crazytankGrowUpDialog:dispose()
	eventDispatcher:removeEventListener("crazytank.growup.push",self.pushListener)
	base:removeFromNeedRefresh(self)

	-- if G_isApplyVersion() then
	-- 	G_rp("public/crazytank/hxtextures/crazytank_grow_card", 1)
	-- else
		G_rp("public/crazytank/crazytank_grow_card", 1)
	-- end
	
	-- G_rp("public/acDbsc_images", 1)

	crazytankVoApi:removeShowedDialog(self)

	self = nil
end

function crazytankGrowUpDialog:close()
    if self.clickBtnFlag then
		crazytankVoApi:sockRequest("get", {}, function ()
			self.super.close(self)

			eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
			eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
		end)
        -- G_SyncData(function()
           
        -- end)
    else
        self.super.close(self)
    end
end

--giftType:1 角色成长 2宝箱成长
function crazytankGrowUpDialog:ctor(layerNum, giftType)
	self.clickBtnFlag = false
	crazytankVoApi:addShowedDialog(self)

	-- if G_isApplyVersion() then
	-- 	G_ap("public/crazytank/hxtextures/crazytank_grow_card", 1, true)
	-- else
		G_ap("public/crazytank/crazytank_grow_card", 1, true)	
	-- end
	
	-- G_ap("public/acDbsc_images", 1)

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum
    self.giftType = giftType
    self:refreshTv()

    local size = CCSizeMake(546, 870)

    local titleStr = getlocal("crazytank_giftlist_cz_title" .. tostring(giftType))

    local dialogBg, titleLb, closeBtn, closeMenu = G_CreateCrazytank_SmallDialog1(size, {titleStr }, handler(self, self.close), self.layerNum ,{addBlackBg = true})

    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(size.width,size.height)
    self:show()

    G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1),
     					CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0, layerNum = self.layerNum, touchNum = 9, anchorCcp = ccp(0.5, 0),callFun=handler(self, self.close)})

	G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1),
     					CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0,layerNum = self.layerNum, touchNum = 9, anchorCcp = ccp(0.5, 1),callFun=handler(self, self.close)})

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,self.layerNum)


   	local py = G_getH(self.bgLayer) - 57

   	local bannerPic = "public/crazytank/crazytank_acgrowup_banner_js.png"
   	if self.giftType and self.giftType == 2 then
   		bannerPic = "public/crazytank/crazytank_acgrowup_banner_bx.png"
   	end
    --banner
    local bannerBg = G_addSp_noPlist(self.bgLayer, bannerPic, ccp(G_getW(self.bgLayer) * 0.5, py),
    					 {anchorCcp = ccp(0.5, 1)})
    self.bannerBg = bannerBg

    self:refreshUnlock()

    --任务列表
    local height = G_getPy(bannerBg) - G_getH(bannerBg) - 25

    local tvSize = CCSizeMake(G_getW(self.bgLayer), height)
    
    local cellHeight = self.rowNum * 90
    local cellSize = CCSizeMake( G_getW(self.bgLayer), cellHeight )

    --普通
	self.tv = G_createTableView(tvSize, 1, cellSize, handler(self, self.tableCellAtIndex) )
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 20)
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(self.tv)

    self.pushListener= function(event,data)
		self:refreshTv()
		self:refreshUnlock()
   	end
    eventDispatcher:addEventListener("crazytank.growup.push",self.pushListener) 

    base:addNeedRefresh(self)
end



function crazytankGrowUpDialog:setPurchaseCooling(rechargeId)
    G_saveMoneyPurchaseCT("crazytankGrowUp", rechargeId)
    self.rechargeId = rechargeId
    self:checkPurchaseCooling(rechargeId)
end

function crazytankGrowUpDialog:checkPurchaseCooling(rechargeId)
    if(not self.btnBuy) then
        return
    end
    local rid = tostring(rechargeId)
    local btnLb =  tolua.cast(self.btnBuy:getChildByTag(99), "CCLabelTTF")
    if btnLb then
        local purchaseCT = G_getMoneyPurchaseCT("crazytankGrowUp", rid)
        if base.serverTime < purchaseCT then
            btnLb:setString(GetTimeStr(purchaseCT - base.serverTime))
            self.btnBuy:setEnabled(false)
            --冷却中
        else
            btnLb:setString(self.btnStr)
            self.btnBuy:setEnabled(true)
            --结束
            self.rechargeId = nil
        end
    end
end

function crazytankGrowUpDialog:tick()
    if self and self.rechargeId then
        self:checkPurchaseCooling(self.rechargeId)
    end
end

function crazytankGrowUpDialog:tableCellAtIndex(cell, cSize, idx, cellCount)

	local bgY = cSize.height - 50

	local icon = nil
	local list = nil
	local desStr = nil
	local iconScale = nil
	local iconOffsetY = 0
	if self.giftType and self.giftType == 1 then --角色
		list = self.rolefdlist
		icon = "commonPropIcon_crazytank_p2.png"
		desStr = getlocal("crazytank_giftlist_cz_r")
		iconScale = 0.43
	else --宝箱
		list =self.boxfdlist
		icon = "commonPropIcon_crazytank_p1.png"
		desStr = getlocal("crazytank_giftlist_cz_b")
		iconOffsetY = -5
	end

	for index, info in ipairs(list) do
	
		local cellBg = G_addSp3(cell, ccp(cSize.width * 0.5, bgY) , "crazytank_acgrowup_cellbg.png", {anchorCcp = ccp(0.5, 0.5)})
		
		local rd1 = FormatItem(info.free,nil,true)[1]
		local icon1 = G_addItem(cellBg,self.layerNum,ccp(70, G_getH(cellBg) * 0.5),70,rd1,{isShowNum = true,anchorCcp = ccp(0.5,0.5)})
		
		local rd2 = FormatItem(info.r,nil,true)[1]
		local icon2 = G_addItem(cellBg,self.layerNum,ccp(290, G_getH(cellBg) * 0.5),70,rd2,{isShowNum = true,anchorCcp = ccp(0.5,0.5)})


		-- local freeSp = G_addSp3(cellBg, ccp(70, G_getH(cellBg) * 0.5) , "Icon_BG.png", {scale = 0.9, anchorCcp = ccp(0.5, 0.5)})
		-- G_addSp3(freeSp, ccp(G_getW(freeSp) * 0.5, G_getH(freeSp) * 0.5 + iconOffsetY) , icon, { scale = iconScale, anchorCcp = ccp(0.5, 0.5)})
		
		-- local numLb= G_addLb(freeSp, ccp( G_getW(freeSp) - 6, 6), "x"..FormatNumber(info.free), G_getLS(20,20), {  zorder = 4, anchorCcp = ccp(1,0)})
        -- local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
        -- numBg:setAnchorPoint(ccp(1,0))
        -- numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-3))
        -- numBg:setPosition(ccp(freeSp:getContentSize().width-5,5))
        -- numBg:setOpacity(150)
        -- freeSp:addChild(numBg,3)


		-- local rSp = G_addSp3(cellBg, ccp(290, G_getH(cellBg) * 0.5) , "Icon_BG.png", {scale = 0.9, anchorCcp = ccp(0.5, 0.5)})
		-- G_addSp3(rSp, ccp(G_getW(rSp) * 0.5, G_getH(rSp) * 0.5 + iconOffsetY) , icon, {scale = iconScale, anchorCcp = ccp(0.5, 0.5)})

		-- local numLb= G_addLb(rSp, ccp( G_getW(rSp) - 6, 6), "x"..FormatNumber(info.r), G_getLS(20,20), {zorder = 4, anchorCcp = ccp(1,0)})
        -- local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
        -- numBg:setAnchorPoint(ccp(1,0))
        -- numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-3))
        -- numBg:setPosition(ccp(rSp:getContentSize().width-5,5))
        -- numBg:setOpacity(150)
        -- rSp:addChild(numBg,3)


		local pos1 = icon1:getParent():convertToWorldSpace( ccp(icon1:getPosition()))
		local pos2 = cell:convertToNodeSpace(pos1)
		local pos3 = icon2:getParent():convertToWorldSpace( ccp(icon2:getPosition()))
		local pos4 = cell:convertToNodeSpace(pos3)

		--等级
		local levelSp = G_addSp3(cell, ccp( (pos2.x + pos4.x) * 0.5, bgY + 10) , "crazytank_acgrowup_lvbg.png", { zorder = 100, anchorCcp = ccp(0.5, 0.5)})
		local levelDesSp = G_addSp3(levelSp, ccp(G_getW(levelSp) * 0.5, 5), "crazytank_acgrowup_lbbg.png", {anchorCcp = ccp(0.5, 1)})
		
		G_addLb(levelSp, ccp( G_getW(levelSp) * 0.5, G_getH(levelSp) * 0.5 ), tostring(info.num), 25,{ anchorCcp = ccp(0.5, 0.5)})
		G_addLb(levelDesSp, ccp( G_getW(levelDesSp) * 0.5, G_getH(levelDesSp) * 0.5 ), desStr, G_getLS(17,17), { anchorCcp = ccp(0.5, 0.5)})

		if info.state == 0 then
			G_addSp3(levelSp, getCenterPoint(levelSp), "crazytank_acgrowup_lvbg.png", { fColor = ccc3(0,0,0), opacity = 100, anchorCcp = ccp(0.5, 0.5)})
		end


		if not self.unlock then
	        G_addScale9Sp2(icon2, ccp(G_getW(icon2) * 0.5, G_getH(icon2) * 0.5), "comBlackMask.png", CCRect(3, 3, 1, 1), CCSizeMake(100,100),
	                    {anchorCcp=ccp(0.5, 0.5), opacity = 170 } )	
			G_addSp3(icon2, ccp(G_getW(icon2) * 0.5, G_getH(icon2) * 0.5), "crazytank_mount_lock.png", { scale = 1, anchorCcp = Anchor.MiddleCenter})        	
		end


		if info.state == 0 then --没完成
			G_addLb(cellBg, ccp( G_getW(cellBg) - 80, 45 ), getlocal("local_war_incomplete"), 
				G_getLS(25,20), { anchorCcp = ccp(0.5, 0.5)})

		elseif info.state == 2 then --领完
			G_addLb(cellBg, ccp( G_getW(cellBg) - 80, 45 ), getlocal("activity_hadReward"), 
				G_getLS(25,20), { anchorCcp = ccp(0.5, 0.5)})
		elseif info.state == 1 then --领

			local onClickFunc = function()
				self.clickBtnFlag = true
				if self.giftType and self.giftType == 1 then --角色
					crazytankVoApi:sockRequest("active.lvlreward", {id = info.id}, function(data)
						if data.reward then
							local rewardList = FormatItem2(data.reward,true,true)
							-- G_takeReward(rewardList, nil, true)
						end
						eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
						
						self:refreshTv()
					end)
				else --宝箱
					crazytankVoApi:sockRequest("active.boxreward", {id = info.id}, function(data)
						if data.reward then
							local rewardList = FormatItem(data.reward)
							G_takeReward(rewardList, nil, true)
						end
						eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
						
						self:refreshTv()
					end)
				end
			end
			--按钮
			local str = getlocal("daily_scene_get")
			G_createBotton(cellBg, ccp( G_getW(cellBg)- 80, 45), {str, G_getLS(24, 21), G_ColorBlack},
					 "crazytank_acgrowup_btn.png", "crazytank_acgrowup_btn.png", "crazytank_acgrowup_btn.png",
					 onClickFunc, 1, -(self.layerNum - 1) * 20 - 4, 5)
		end

		--进度条
		if index ~= self.rowNum then
			local proTag = index + 1
			local bgTag = index * 1000 + 1
		    local scaleX = 1
		    local scaleY = 1
		    AddProgramTimer(cell, ccp( G_getPx(levelSp), G_getPy(levelSp)  - 50 ), 
		         proTag, 25, nil, "crazytank_acgrowup_probg.png", "crazytank_acgrowuppro.png", bgTag, scaleX, scaleY, nil, ccp(0,1), 20)
		    local prog = cell:getChildByTag(proTag)
		    prog = tolua.cast(prog, "CCProgressTimer")
		    prog:setPercentage(info.percent)
		    local progBg = cell:getChildByTag(bgTag)
		    prog:setAnchorPoint(ccp(0.5, 0.5))
		    progBg:setAnchorPoint(ccp(0.5, 0.5))
		end

		bgY = bgY - 90
	end

end


function crazytankGrowUpDialog:refreshTv()
    if self.giftType and self.giftType == 1 then
    	local growData = crazytankVoApi:getRoleGrowUpData()
    	self.rolefdlist = growData.rolefdlist
    	self.giftCfg = growData.giftCfg[2]
    	self.unlock = growData.unlock
    	self.rowNum = SizeOfTable(self.rolefdlist)
    else
    	local growData = crazytankVoApi:getBoxGrowUpData()
    	self.boxfdlist = growData.boxfdlist
		self.giftCfg = growData.giftCfg[3]
    	self.unlock = growData.unlock
    	self.rowNum = SizeOfTable(self.boxfdlist)
    end	

    if self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function crazytankGrowUpDialog:refreshUnlock()
	self.bannerBg:removeAllChildrenWithCleanup(true)
	require("luascript/script/game/gamemodel/activity/acFtyxVoApi")
	local payStr = crazytankVoApi:getGiftRMB(self.giftCfg)
	local onClickFunc = function()
			if G_curPlatName()=="0" then 
				-- ------- 直购测试接口 --------
				local function realSwitchSubTab(fn,data)
					local ret,sData=base:checkServerData(data)
					if ret==true and sData then
						self:closeAllView()
					end
				end
				local parStr=(zgmatchCfg.kxz  + self.giftCfg.chargeCN - 1).."_".. self.giftCfg.type
				-- self:refreParentRedPoint()
				socketHelper:ftyx_testpay(parStr,realSwitchSubTab)
				----- 直购测试接口 --------
			else
				local parStr=(zgmatchCfg.kxz  + self.giftCfg.chargeCN - 1).."_".. self.giftCfg.type
				if G_isZhCN() == false then
					parStr=(zgmatchCfg.kxz + self.giftCfg.chargeDe - 1).."_"..self.giftCfg.type
					-- self:refreParentRedPoint()
					G_goZeroPay(self.giftCfg.chargeDe, parStr, self.layerNum)
					self:closeAllView()
				else
					-- self:refreParentRedPoint()
					vipVoApi:gotoRecharge_forZeroPay(self.giftCfg.chargeCN, parStr)
					self:closeAllView()
				end
			end
	end

	--按钮
	self.btnStr = payStr
	if G_isGermony() then
		self.btnStr = payStr
	end
	self.btnBuy = G_createBotton(self.bannerBg, ccp( G_getW(self.bannerBg) * 0.5, 45), nil,
				 "crazytank_acgrowup_unlockbtn1.png", "crazytank_acgrowup_unlockbtn2.png", "crazytank_acgrowup_unlockbtn1.png",
				 onClickFunc, 1, -(self.layerNum - 1) * 20 - 4, 5)
	local lb = G_addLb(self.btnBuy, ccp( G_getW(self.btnBuy) * 0.5, G_getH(self.btnBuy) * 0.5 ), self.btnStr, G_getLS(25,21), 
					{ fColor = G_ColorBlack,  tag = 99, anchorCcp = ccp(0.5, 0.5)})

	if self.unlock then
		self.btnBuy:setEnabled(false)
		lb:setString(getlocal("command_finish_tip"))
	end
end

function crazytankGrowUpDialog:closeAllView()
	self:close()
	crazytankScene:dispose()
end

return crazytankGrowUpDialog