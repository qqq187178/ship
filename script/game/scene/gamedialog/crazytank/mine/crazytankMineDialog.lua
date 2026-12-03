--[[
	采矿主页面
]]

local crazytankMineDialog = commonDialog:new() --class("crazytankMineDialog", commonDialog:new())

function crazytankMineDialog:new(layerNum)
	local nc={}
	setmetatable(nc,self)
    self.__index=self
	self.layerNum = layerNum

	self.selectPropIdx = 1 --默认镐头
	self.touchType = nil -- 1:点击道具
	self.originY = G_iphoneType_4 and -32 or -44
	self.blockSize = G_iphoneType_4 and 64.5 or 91
	self.blockOffsetY = G_iphoneType_4 and 64.5 or 91
	self.blockScale = self.blockSize / 91
	-- if G_getIphoneType() == G_iphoneX then
	-- 	self.originY = -32
	-- 	self.blockSize = 64.5
	-- 	self.blockOffsetY = 64.5
	-- 	self.blockScale = self.blockSize / 91
	-- end
	G_ap("public/shipFormation/acMining")
	G_ap("public/shipFormation/acMiningEff1")
	G_ap("public/shipFormation/acMiningEff2", 1)
	G_ap("public/shipFormation/acCrazytankMountFirst_iconEffect", 1)
	G_ap("public/shipFormation/crazywk_study2", nil, true)
	G_ap("public/shipFormation/crazymine_effect")

	--新加 移植挖矿
	G_ap("public/crazytank/crazytank_imgs3", nil, true)
	G_ap("public/crazytank/acOpenBoxImage")     
	G_ap("public/crazytank/crazytank_loadingUI") 
	G_ap("public/crazytank/crazytank_equipimgs")
	return nc
end

function crazytankMineDialog:dispose()
	eventDispatcher:removeEventListener("mini.res.refresh",self.refreshResLis)
	eventDispatcher:removeEventListener("overADay",self.lisOverDay)
	eventDispatcher:removeEventListener("crazy.mine.layer",self.refreshLayerLis)


  	G_rp("public/shipFormation/acMining")
  	G_rp("public/shipFormation/acMiningEff1")
  	G_rp("public/shipFormation/acMiningEff2", 1)
  	G_rp("public/shipFormation/acCrazytankMountFirst_iconEffect", 1)
  	G_rp("public/shipFormation/crazywk_study2")
  	G_rp("public/shipFormation/crazymine_effect")

  	self.underStudyPanel = nil
  	self.cdTime = 0
end

function crazytankMineDialog:initTableView()
    self.panelLineBg:setVisible(false)
    -- self.panelBottomLine:setVisible(false)

    -- local titleBg = G_addSp3(self.bgLayer, ccp(G_SW * 0.5, G_SH), "crazytank_newCommonTitleBg.png", {anchorCcp = ccp(0.5,1), zorder = 99})
    -- G_addSp3(self.bgLayer, ccp(G_SW, G_SH), "crazytank_newCommonCloseBtn.png", {anchorCcp = ccp(1,1), zorder = 99})
    -- G_addLb(titleBg, ccp(G_getW(titleBg) * 0.5, G_getH(titleBg) * 0.5), getlocal("crazywk_title"), 32, {anchorCcp = Anchor.MiddleCenter})
    

	if not G_isIphone5() then
	    G_addSp_noPlist(self.bgLayer, "public/shipFormation/mining_scrollbg.jpg", ccp( G_getW(self.bgLayer) * 0.5 , 400), { anchorCcp=ccp(0.5, 1)})
	end


    self.bigBg = G_addSp_noPlist(self.bgLayer, "public/shipFormation/crazytank_mine_bigbg.png", ccp( G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer) - 79), { childNum = 1, anchorCcp=ccp(0.5, 1)})
    
	local bottomPosY = G_iphoneType_4 and G_getH(self.bigBg) - (G_SH - 79) or 0
    self.bottomBg = G_addSp_noPlist(self.bigBg, "public/shipFormation/crazytank_mine_bgbottom.png", ccp( G_getW(self.bigBg) * 0.5, bottomPosY), { childNum = 1,anchorCcp=ccp(0.5, 0)})
    
	if G_iphoneType_4  then
    	for i = 1, 2 do
    		G_addSp3(self.bigBg, (i == 2) and ccp(G_getW(self.bigBg) - 47, G_getH(self.bigBg) - 342) or ccp(47, G_getH(self.bigBg) - 342), "mining_mapbuchong.png", {anchorCcp = (i == 2) and ccp(1, 1) or ccp(0, 1), flipX = (i == 1) and true or false, zorder = 5})
    	end
    end

    --提示
    local rightBtnX = G_getW(self.bigBg) - 50
    local rightBtnY = G_getH(self.bigBg) - 50

    local strTb, formatTb = {}, {}
    for k = 1, 4 do
        local str = getlocal("crazytank_mine_i_" .. k)
        table.insert(strTb, str)
    end

    local function showRuleInfo()
    	require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
		tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("dialog_title_prompt"), 
			strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})
    end
    -- local tipBtn = G_createBotton(self.bigBg, ccp(rightBtnX, rightBtnY) ,nil,"menuinfoicon.png","menuinfoicon.png","menuinfoicon.png",showRuleInfo, 
    --                     1, -(self.layerNum - 1) * 20 - 5, 10, nil, ccp(0.5, 0.5))    

	--搞头
	local pickaxePy = G_getH(self.bigBg) - 320

	local pickaxeBg = G_addScale9Sp2(self.bigBg, ccp(10, pickaxePy ) , "mining_numbg.png",
                CCRect(14, 14, 1, 1), CCSizeMake(160, 32), {anchorCcp=ccp(0, 0.5)} )
    G_addSp3(pickaxeBg, ccp(0, G_getH(pickaxeBg) * 0.5) , "crazytank_p34.png", {scale = 0.4, anchorCcp = ccp(0, 0.5)})
	self.pickaxeLb = G_addLb(pickaxeBg, ccp(G_getW(pickaxeBg) * 0.5 + 8, G_getH(pickaxeBg) * 0.5 ), "0/10", G_getLS(22, 22), 
                    {anchorCcp = ccp(0.5, 0.5), bold = true, fColor = G_ColorWhite })	
	

	local clickBuy = function()
		local buyNum, cost, maxBuyNum, getNum = crazytankMineVoApi:getBuyPayData()

		if buyNum >= maxBuyNum then --不让买了
	        local tipStr = getlocal("ac_mining_buy_max")
	        --飘字
	        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
	                tipStr, 28)	
		else
			--弹窗 --二次确认
	       	local tipStr = getlocal("crazytank_mine_buy_tip", {cost, getNum})  
	       	local buyCall = function()
        
                -- local b1num = crazytankVoApi:getResourceNum("b1")
				local b1num = playerVoApi:getGems()
                if cost > b1num then
					local function jumpGemDlg()
						vipVoApi:showRechargeDialog(self.layerNum+2)
					end
					smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),jumpGemDlg,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1)
                	-- crazytankVoApi:openFirstDialog(self.layerNum + 1)
                else
		       		crazytankMineVoApi:buyPickaxe(function()
				        local tipStr = getlocal("ac_mining_buy_success", {getNum})
				        --飘字
				        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
				                tipStr, 28)	
		       			--刷新镐头数量
		       			-- crazytankVoApi:consumeRes("b1", cost)
						local diffGems = playerVoApi:getGems()-cost
						playerVoApi:setValue("gems",diffGems)
						
		       			self:refreshRes()
		       			self:refreshPickaxeNum()
		       		end)
                end
	       	end   

            local cancleCallback = function() --取消
            end
            smallDialog:showSureAndCancle("graybg", 
                CCSizeMake(550, 400), CCRect(0, 0, 400, 350), 
                CCRect(168, 86, 10, 10), buyCall, 
                getlocal("dialog_title_prompt"),  
                tipStr, nil, self.layerNum + 1, nil, nil, cancleCallback) 

		end
	end --ccp(1, 0.5)
	self.buyBtn = G_addBtn(pickaxeBg,self.layerNum,ccp(G_getW(pickaxeBg), G_getH(pickaxeBg) * 0.5) ,nil,"newUI_plusBtn.png","newUI_plusBtn.png",clickBuy, {anchorCcp = ccp(1, 0.5)})  
	--倒计时
	self.pickaxeTimeLb = G_addWrapLb2(pickaxeBg, ccp(G_getW(pickaxeBg) + 5, G_getH(pickaxeBg) * 0.5 ), "", G_getLS(22, 18), 280, {anchorCcp = ccp(0, 0.5),fColor = G_ColorOrange2 , bold = true})


	--令牌拼合 
	local function onClickStudy()
		if G_checkClickEnable()==false then
			do return end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		if(otherGuideMgr.isGuiding) then
            return
        end
		--宝石拼合
    	shipFormationVoApi:showFMMergeGemDialog(self.layerNum + 1)
    end
	local studyBtn = G_addBtn(self.bigBg,self.layerNum,ccp(G_getW(self.bigBg)/2, G_getH(self.bigBg) - 163 ) ,nil,"mining_btn_lpph.png","mining_btn_lpph.png",onClickStudy, {anchorCcp = ccp(0.5, 0.5)})  
    -- local studyBtn = G_createBotton(self.bigBg, ccp( G_getW(self.bigBg)/2, G_getH(self.bigBg) - 163 ) ,nil,"mining_btn_lpph.png","mining_btn_lpph.png","mining_btn_lpph.png",onClickStudy, 
    --                     1, -(self.layerNum - 1) * 20 - 5, 10, nil, ccp(0.5, 0.5))   
    self.studyBtn = studyBtn
	local n_bg = G_addSp(studyBtn,ccp(G_getW(studyBtn) / 2,12),"mining_pro_numbg.png",{layerNum = self.layerNum,anchorCcp = ccp(0.5,1)})
	local t_name = G_addWrapLb(n_bg, getCenterPoint(n_bg),getlocal("ac_mining_btn_title2"), G_getLS(20,18),180, {anchorCcp=ccp(0.5,0.5), lbType="center"})


	--令牌商店
	local function onClickShop()
		if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
		if(otherGuideMgr.isGuiding) then
            return
        end
		shipFormationVoApi:showFMShopDialog(self.layerNum + 1)
    end
	local shopBtn = G_addBtn(self.bigBg,self.layerNum,ccp(48, G_getH(self.bigBg) - 172) ,nil,"mining_btn_lpsd.png","mining_btn_lpsd.png",onClickShop, {anchorCcp = ccp(0.5, 0.5)})  
	local s_bg = G_addSp(shopBtn,ccp(G_getW(shopBtn) / 2,0),"mining_pro_numbg.png",{layerNum = self.layerNum,anchorCcp = ccp(0.5,1)})
	local t_name = G_addWrapLb(s_bg, getCenterPoint(s_bg),getlocal("ac_mining_btn_title1"), G_getLS(20,18),180, {anchorCcp=ccp(0.5,0.5), lbType="center"})


	--令牌购买
	local function onClickBuy()
		if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
		local backCall = function(able)
			if able then		--领取
				self:refreshExcavateProp() --刷新底部三个道具
				self:refreshPickaxeNum()
				--刷新礼包红点
				self.redPoint:setVisible(shipFormationVoApi:getGiftRedPoint())
			else				--购买完把本界面也关了
				self:close()
			end
		end
    	shipFormationVoApi:showFMGiftSD(self.layerNum + 1,backCall)
    end
	local buyBtn = G_addBtn(self.bigBg,self.layerNum,ccp(G_SW- 49, G_getH(self.bigBg) - 172) ,nil,"mining_btn_lpgm.png","mining_btn_lpgm.png",onClickBuy, {anchorCcp = ccp(0.5, 0.5)})  
	local b_bg = G_addSp(buyBtn,ccp(G_getW(buyBtn) / 2,12),"mining_pro_numbg.png",{layerNum = self.layerNum,anchorCcp = ccp(0.5,1)})
	local t_name = G_addWrapLb(b_bg,  getCenterPoint(b_bg),getlocal("ac_mining_btn_title3"), G_getLS(20,18),180, {anchorCcp=ccp(0.5,0.5), lbType="center"})
	self.redPoint = G_addRedPointSp(buyBtn)
	self.redPoint:setVisible(shipFormationVoApi:getGiftRedPoint())
    -- self.studyRoomLb = LabelTTFWithOutline:create(getlocal("crazytank_mine_study"), G_getLS(22, 18), true, G_ColorWhite, G_ColorBlack)
    -- self.studyRoomLb:setAnchorPoint(ccp(0.5, 0.5))
    -- self.studyRoomLb:setPosition(ccp(G_getW(self.bigBg) * 0.5, G_getH(self.bigBg) - 220))
    -- self.bigBg:addChild(self.studyRoomLb)

    self:refreshRes()
    self:refreshPickaxeTime()
    self:refreshMap()
    self:refreshPickaxeNum()
    self:refreshExcavateProp()
    self:refreshCurrentLine(true)
    -- self:refreshGift()
    self:refreshRedpoint()
    self:refreshLayerReward()

    crazytankMineVoApi:checkSkillStudyFinishedShow(self.layerNum + 2)

    --正在研究的技能信息显示
    -- local skillID = crazytankMineVoApi:getUnderStudySkillID()
    -- if skillID then
    --     self:showUnderStudyInfo()
    -- end

	local priority = -(self.layerNum-1)*20 - 2
    self.dialogLayer:registerScriptTouchHandler(handler(self, self.touchEvent) , false, priority, false)
    self.dialogLayer:setTouchPriority(priority)
    self.dialogLayer:setTouchEnabled(true)

    self.refreshResLis = function()
    	self:refreshRes() --金矿 银行 金币
    	self:refreshPickaxeTime() --刷新倒计时
    	self:refreshPickaxeNum() --刷新镐头数量
    	self:refreshExcavateProp() --刷新底部三个道具
    	self:refreshGift()
    	self:refreshRedpoint()
   	end
    eventDispatcher:addEventListener("mini.res.refresh", self.refreshResLis) --刷新资产

    self.lisOverDay = handler(self, self.overDay) --跨天
    eventDispatcher:addEventListener("overADay", self.lisOverDay)


    self.refreshLayerLis = function()
    	self:refreshLayerReward()
    	self:refreshRes() --金矿 银行 金币
    	self:refreshPickaxeTime() --刷新倒计时
    	self:refreshPickaxeNum() --刷新镐头数量
    	self:refreshExcavateProp() --刷新底部三个道具
   	end
    eventDispatcher:addEventListener("crazy.mine.layer", self.refreshLayerLis) --刷新资产

	self:refreshTime()
 
 	-- if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 292 then
 	-- 	crazyTankGuideMgr:setGuideStepField(293)
    -- 	crazyTankGuideMgr:toNextStep()
 	-- end

	if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==214)then
        otherGuideMgr:toNextStep()
    end
 
end

function crazytankMineDialog:refreshLayerReward()
	-- local canGet, willGet = crazytankMineVoApi:getLayerReward()
	-- local layerRewardTag = 1008
	-- if self.bigBg:getChildByTag(layerRewardTag) then
	-- 	self.bigBg:getChildByTag(layerRewardTag):removeFromParentAndCleanup(true)
	-- end

	-- --镐头
	-- local py = 45
	-- if not G_isIphone5() then
	-- 	py = py + 180
	-- end

	-- local layerRewardNode = CCNode:create()
	-- self.bigBg:addChild(layerRewardNode)
	-- layerRewardNode:setPosition(G_getW(self.bigBg) - 50 , py)
	-- layerRewardNode:setTag(layerRewardTag)

	-- local rewardLayer = nil
	-- local value = nil
	-- if next(canGet) then
	-- 	local lastReward = canGet[next(canGet)]
	-- 	value = lastReward.reward[#lastReward.reward]
	-- 	rewardLayer = lastReward.layer
	-- else
	-- 	value = willGet.reward[#willGet.reward]
	-- 	rewardLayer = willGet.layer
	-- end

	-- local isize = 50
    -- local icon,iconScale
    -- icon,iconScale=G_getItemIcon(value, isize ,true,self.layerNum,function() 
    -- 	if next(canGet) then
    -- 		if SizeOfTable(canGet) == 1 then --直接领
	-- 	    	crazytankMineVoApi:draw(function(reward)
	-- 	    		FormatItem2(reward, nil, true)
	-- 	    		eventDispatcher:dispatchEvent("crazy.mine.layer")
	-- 	    	end)
    -- 		else --弹板领
	-- 		    local crazytankMineLayerRewardDialog = require "luascript/script/game/scene/gamedialog/crazytank/mine/crazytankMineLayerRewardDialog"
	-- 		    crazytankMineLayerRewardDialog:create( self.layerNum + 1, canGet)
    -- 		end
    -- 	else
	-- 		return true-- G_showNewPropInfo(self.layerNum + 1, true, true, nil, value, nil, nil, nil, nil, true)
    -- 	end

    -- end)
    -- icon:setTouchPriority(-(self.layerNum-1)*20-2)
    -- icon:setAnchorPoint(ccp(0.5, 0.5))
    -- icon:setPosition(0, 0)

    -- local numLb=GetTTFLabel("x"..FormatNumber(value.num),20)
    -- numLb:setAnchorPoint(ccp(1,0))
    -- numLb:setPosition( G_getW(icon) - 6, 6)
    -- layerRewardNode:addChild(icon, 1)

    -- icon:addChild(numLb,4)
    -- numLb:setScale(1/iconScale)

    -- local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
    -- numBg:setAnchorPoint(ccp(1,0))
    -- numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-3))
    -- numBg:setPosition(ccp(icon:getContentSize().width-5,5))
    -- numBg:setOpacity(150)
    -- icon:addChild(numBg,3)	

    -- local lastNum = willGet.layer - crazytankMineVoApi:getCurrentDepth()
	-- local str = getlocal("crazytank_mine_layerLast", { lastNum})
  	-- G_addWrapLb2(layerRewardNode, ccp(0, -25), str, G_getLS(18, 17), isize * 2, {anchorCcp = ccp(0.5, 1), lbType = "center", fColor =G_ColorYellowPro })

  	-- if next(canGet) then

    --     local spcSp = CCSprite:createWithSpriteFrameName("crazymine_layereffect1.png")
    --     local spcArr = CCArray:create()
    --     for index = 1, 10 do
    --         local nameStr = "crazymine_layereffect"..index..".png"
    --         local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
    --         spcArr:addObject(frame)
    --     end
    --     local animation = CCAnimation:createWithSpriteFrames(spcArr)
    --     animation:setDelayPerUnit(0.08)
    --     local animate = CCAnimate:create(animation)
    --     spcSp:setAnchorPoint(ccp(0.5, 0.5))
    --     spcSp:setPosition(0,0)
    --     layerRewardNode:addChild(spcSp)
    --     spcSp:runAction(CCRepeatForever:create(animate))
    --     spcSp:setScale(0.5)
  	-- end

end

function crazytankMineDialog:refreshGift()
	-- if self.bigBg:getChildByTag(1111) then
	-- 	local sp = tolua.cast(self.bigBg:getChildByTag(1111), "CCSprite")
	-- 	sp:removeFromParentAndCleanup(true)
	-- end

	-- local _, allBuy = crazytankMineVoApi:getMineFirstGiftData()
	-- if not allBuy then
	--  	--礼包入口
	--     local giftSp = G_addSp3(self.bigBg, ccp( G_getW(self.bigBg) - 50 , G_getH(self.bigBg) - 170) , "mining_crazy_icon.png", { clickWait = true, layerNum = self.layerNum,  anchorCcp = ccp(0.5, 0.5), callFun = function()
	--     	crazytankMineVoApi:openGiftDialog(self.layerNum + 1)
	--     end})
	-- 	G_addWrapLb2(giftSp, ccp(G_getW(giftSp) / 2, 18), getlocal("crazytank_mine_gift"), G_getLS(17, 17), G_getW(giftSp) * 1.5, {anchorCcp = ccp(0.5, 0.5),lbType = "center" , bold = true})
	-- 	giftSp:setTag(1111)


	-- 	do --礼包上特效
	-- 		local anctionSp = G_addSp3(giftSp, getCenterPoint(giftSp), "acCrazytankMountFirst_iconEffect1.png", { anchorCcp = ccp(0.5, 0.5)})
	-- 	    anctionSp:setOpacity(200)
	-- 	    local sArr = CCArray:create()
	-- 	    for kk = 1, 10 do
	-- 	        local nameStr = "acCrazytankMountFirst_iconEffect"..kk..".png"
	-- 	        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
	-- 	        sArr:addObject(frame)
	-- 	    end
	-- 	    local animation = CCAnimation:createWithSpriteFrames(sArr)
	-- 	    animation:setDelayPerUnit(0.1)
	-- 	    anctionSp:runAction( CCRepeatForever:create(CCAnimate:create(animation)	) ) 
	-- 	end


	-- end
end


function crazytankMineDialog:refreshTime()

end

--跨天
function crazytankMineDialog:overDay()
	crazytankMineVoApi:get(function()
    	self:refreshRes() --金矿 银行 金币
    	self:refreshPickaxeTime() --刷新倒计时
    	self:refreshPickaxeNum() --刷新镐头数量
	end)
end

function crazytankMineDialog:touchEvent(eventType, x, y, touch)
	if eventType =="began" then
		self.moveX = x
		self.moveY = y


		if self.touchType and self.touchType == 1 then --点击道具按钮
			local rect = self.mapBg:boundingBox()
			local point = self.mapBg:getParent():convertToNodeSpace(ccp(x, y))
			if rect:containsPoint(point) then --去选矿
				self:hideBlockFlag()
				self:setSelectFlag(x, y, nil)

				return true
			else
				for key, value in pairs(self.propBtnTb) do
					local rect = value.btn:boundingBox()
					local point = self.bigBg:convertToNodeSpace(ccp(x, y))
					if rect:containsPoint(point) then 

						if key ~= self.selectPropIdx then --切换选择的道具
							if value.num > 0 then
								self.touchType = 2 --切换道具
								return true
							else
						        local tipStr = getlocal("ac_mining_use_no_tip3")
						        --飘字
						        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
						                tipStr, 28)	
								return false
							end
						else --拖动道具
							if value.num > 0 then

								self.touchType = nil
								return true
							else
						        local tipStr = getlocal("ac_mining_use_no_tip3")
						        --飘字
						        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
						                tipStr, 28)	
								return false
							end
						end
					end
				end

				return false
			end
		else

			local rect = self.mapBg:boundingBox()
			local point = self.mapBg:getParent():convertToNodeSpace(ccp(x, y))
			if rect:containsPoint(point) then --没选道具直接点矿了
				local default = self.propBtnTb[self.selectPropIdx]
				if default.num > 0 then
					self:hideBlockFlag()
					self:setSelectFlag(x, y, nil)
					self.touchType = 1

					return true
				else
			        local tipStr = getlocal("ac_mining_use_no_tip3")
			        --飘字
			        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
			                tipStr, 28)	
					return false
				end
			else
				for key, value in pairs(self.propBtnTb) do
					local rect = value.btn:boundingBox()
					local point = self.bigBg:convertToNodeSpace(ccp(x, y))
					if rect:containsPoint(point) then

						if value.num > 0 then
							self.selectPropIdx = key
							return true
						else
					        local tipStr = getlocal("ac_mining_use_no_tip3")
					        --飘字
					        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
					                tipStr, 28)	
							return false
						end
					end
				end
			end
		end

		return false
	elseif eventType =="moved" then
		self:hideBlockFlag()

		if self.touchType and self.touchType == 1 then --点击按钮后 选择矿 不需要移动道具

			self:setSelectFlag(x, y, nil)

		elseif self.touchType and self.touchType == 2 then --切换选择按钮 什么都不需要做

		else
			local selectProp = self.propBtnTb[self.selectPropIdx]
			selectProp.noSp:setVisible(false)

			local offsetX = x - self.moveX
			local offsetY = y - self.moveY
			local propSp = selectProp.icon
			local propSpX = propSp:getPositionX() +  offsetX
			local propSpY = propSp:getPositionY() +  offsetY
			propSp:setPosition(propSpX, propSpY)


			self:setSelectFlag(x, y, selectProp)

			self:showBtnSelectSp()
		end
		
		self.moveX = x
		self.moveY = y

	elseif eventType =="ended" then
		if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==218)then
			otherGuideMgr:toNextStep()
		end
		if self.touchType and self.touchType == 2 then --切换选择按钮
			local btnIdx = self:getCurrentClickBtn(x, y)
			if btnIdx then
				self.touchType = 1
				if btnIdx ~= self.selectPropIdx then --切换选择
					self.selectPropIdx = btnIdx
					self:showBtnSelectSp()
				end
			else
				self.touchType = nil --取消选择
			end
		else
			local touchProp = false
			local btnIdx = self:getCurrentClickBtn(x, y)
			if btnIdx and btnIdx == self.selectPropIdx then 
				touchProp = true
			end

			if touchProp and (math.abs(self.moveX - x) < 5 or math.abs(self.moveY - y) < 5) then --点击
				--刷新下按钮选中状态
				self.touchType = 1 --点击按钮

				self:showBtnSelectSp()
				self:resetBtn()
			else
				self:hideBlockFlag()
				local curRow = 1 --当前页面行
				for realRow = self.currentPageBegin, self.currentPageEnd do
					local rolTb = self.allBlockTb[realRow]
					for col, block in pairs(rolTb) do
						local rect = block.blockSp:boundingBox()
						local point = block.blockSp:getParent():convertToNodeSpace(ccp(x, y))
						if rect:containsPoint(point) then

							if self.selectPropIdx == 1 then --镐头 单个
								if block:isUsePickaxe() then
									self:useProp(self.selectPropIdx, curRow, col, realRow)
								else
							        local tipStr = getlocal("ac_mining_use_no_tip2")
									
							        --飘字
							        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
							                tipStr, 28)	

							        if self.touchType and self.touchType == 1 then

							        else
										self:resetBtn()
										self.touchType = nil
							       	end						
								end
							else 
								if block:isUseDrillOrBomb() then
									self:useProp(self.selectPropIdx, curRow, col, realRow)
								else
							        local tipStr = getlocal("ac_mining_use_no_tip1")
							        --飘字
							        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
							                tipStr, 28)	
							        if self.touchType and self.touchType == 1 then

							        else
										self:resetBtn()
										self.touchType = nil
							       	end	       							
								end					
							end

							return
						end
					end

					curRow = curRow + 1
				end

				self:resetBtn()
			end
		end
	else
		self.touchType = nil
		self:showBtnSelectSp()
		self:hideBlockFlag()
		self:resetBtn()
	end
end

--当前点击按钮
function crazytankMineDialog:getCurrentClickBtn(x, y)
	for key, value in pairs(self.propBtnTb) do
		local rect = value.btn:boundingBox()
		local point = self.bigBg:convertToNodeSpace(ccp(x, y))
		if rect:containsPoint(point) then
			return key
		end
	end
end

--当前选中哪个按钮?
function crazytankMineDialog:showBtnSelectSp()
	for key, value in pairs(self.propBtnTb) do
		if self.selectPropIdx and self.selectPropIdx == key then
			value.selectSp:setVisible(true)
		else
			value.selectSp:setVisible(false)
		end
	end
end

--道具按钮恢复原始位置
function crazytankMineDialog:resetBtn()
	local selectProp = self.propBtnTb[self.selectPropIdx]
	selectProp.icon:setPosition(selectProp.pos)
	selectProp.noSp:setVisible(false)
end

--使用道具
function crazytankMineDialog:useProp(_type, row, col, realRow)
	self:resetBtn()
	self.touchType = nil

	local oldDepth = crazytankMineVoApi:getCurrentDepth()
	local swallsp = G_addScale9Sp2(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer) - 80) , "comBlackMask.png", CCRect(3, 3, 1, 1), CCSizeMake( G_VisibleSizeWidth , G_VisibleSizeHeight),
                    			{anchorCcp=ccp(0.5, 1), opacity = 0, layerNum = self.layerNum + 1,callFun = function() end } )

	
	self.oldMapData, self.oldPageBegin, self.oldPageEnd = crazytankMineVoApi:getMapData()
	local refreshFunc = function()
    	--刷新地图
    	self:refreshMap()
    	self:refreshPickaxeTime() --刷新倒计时
    	self:refreshPickaxeNum() --刷新镐头数量
		self:refreshExcavateProp() 
		self:refreshCurrentLine()

		local pickaxeNum = crazytankMineVoApi:getPropNum("p34")
		local bombNum = crazytankMineVoApi:getPropNum("p35")
		local drillNum = crazytankMineVoApi:getPropNum("p36")

		if _type == 2 or _type == 3 then
			if bombNum == 0 and _type == 2 then --使用炸弹后数量为0
				self.selectPropIdx = 1
				self:showBtnSelectSp()
			elseif drillNum == 0 and _type == 3 then --使用钻头后数量为0
				self.selectPropIdx = 1
				self:showBtnSelectSp()
			end
		end
	end

	local moveFunc = function() --移动
		local currentDepth = crazytankMineVoApi:getCurrentDepth()
		
		-- print("currentDepth ===> ", currentDepth)
		-- print("oldDepth ===> ", oldDepth)
		local scrollSwallsp = G_addScale9Sp2(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer) - 80) , "comBlackMask.png", CCRect(3, 3, 1, 1), CCSizeMake( G_VisibleSizeWidth , G_VisibleSizeHeight),
	                    			{anchorCcp=ccp(0.5, 1), opacity = 0, layerNum = self.layerNum + 1,callFun = function() end } )

	    if oldDepth == currentDepth then --没有移动
	    	scrollSwallsp:removeFromParentAndCleanup(true)
	    elseif oldDepth < 6 and currentDepth <= 6 then --只是移动线
	    	local moveNum = currentDepth - oldDepth
			local offset = moveNum * self.blockOffsetY
			local time = moveNum * 0.5

			--特效
			local effSp = G_addSp3(self.lineSp, ccp(G_getW(self.lineSp) * 0.5, G_getH(self.lineSp) * 0.5 + 30) , "mining_light_1.png", {anchorCcp = ccp(0.5, 0.5)})
		    local arr=CCArray:create()
		    for kk=1,10 do
		        local nameStr="mining_light_"..kk..".png"
		        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		        arr:addObject(frame)
		    end

		    local animation=CCAnimation:createWithSpriteFrames(arr)
		    animation:setDelayPerUnit(0.2)
		    local rep = CCRepeatForever:create(CCAnimate:create(animation))
		    effSp:runAction(rep)

		    local acArr = CCArray:create()
		    acArr:addObject(CCMoveBy:create(time,ccp(0, -offset  )))
		    acArr:addObject(CCCallFunc:create(function()
		    	effSp:removeFromParentAndCleanup(true)
		    	scrollSwallsp:removeFromParentAndCleanup(true)
		    end)) 
			self.lineSp:runAction(CCSequence:create(acArr))

		elseif oldDepth < 6 and currentDepth > 6 then --线和地图一起移动
			--移动线
	    	local moveLineNum = 6 - oldDepth
			local offsetLine = moveLineNum * self.blockOffsetY
			local timeLine = moveLineNum * 0.5
			local deleteNum = 0
			--特效
			local effSp = G_addSp3(self.lineSp, ccp(G_getW(self.lineSp) * 0.5, G_getH(self.lineSp) * 0.5 + 30) , "mining_light_1.png", {anchorCcp = ccp(0.5, 0.5)})
		    local arr=CCArray:create()
		    for kk=1,10 do
		        local nameStr="mining_light_"..kk..".png"
		        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		        arr:addObject(frame)
		    end

		    local animation=CCAnimation:createWithSpriteFrames(arr)
		    animation:setDelayPerUnit(0.2)
		    local rep = CCRepeatForever:create(CCAnimate:create(animation))
		    effSp:runAction(rep)

		    local acArr = CCArray:create()
		    acArr:addObject(CCMoveBy:create(timeLine,ccp(0, -offsetLine  )))
		    acArr:addObject(CCCallFunc:create(function()
		    	deleteNum = deleteNum + 1
		    	if deleteNum == 2 then
		    		effSp:removeFromParentAndCleanup(true)
		    		scrollSwallsp:removeFromParentAndCleanup(true)
		    	end
		    	
		    end)) 
			self.lineSp:runAction(CCSequence:create(acArr))

			--移动地图
	    	local moveMapNum = currentDepth - 6
			local offsetMap = moveMapNum * self.blockOffsetY
			local timeMap = moveMapNum * 0.5

		    local acArr = CCArray:create()
		    acArr:addObject(CCMoveBy:create(timeMap,ccp(0,offsetMap)))
		    acArr:addObject(CCCallFunc:create(function()
		    	deleteNum = deleteNum + 1
		    	if deleteNum == 2 then
		    		effSp:removeFromParentAndCleanup(true)
		    		scrollSwallsp:removeFromParentAndCleanup(true)
		    	end
		    end)) 

			self.mapNode:runAction(CCSequence:create(acArr))			

		elseif oldDepth >= 6 then --移动地图
	    	local moveNum = currentDepth - oldDepth
			local offset = moveNum * self.blockOffsetY
			local time = moveNum * 0.5

			local effSp = G_addSp3(self.lineSp, ccp(G_getW(self.lineSp) * 0.5, G_getH(self.lineSp) * 0.5 + 30) , "mining_light_1.png", {anchorCcp = ccp(0.5, 0.5)})
		    local arr=CCArray:create()
		    for kk=1,10 do
		        local nameStr="mining_light_"..kk..".png"
		        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		        arr:addObject(frame)
		    end
		    local acArr = CCArray:create()
		    acArr:addObject(CCMoveBy:create(time,ccp(0,offset)))
		    acArr:addObject(CCCallFunc:create(function()
		    	effSp:removeFromParentAndCleanup(true)
		    	scrollSwallsp:removeFromParentAndCleanup(true)
		    end)) 

			self.mapNode:runAction(CCSequence:create(acArr))
	    end		
	end

	local tmpNode = self.allBlockTb[realRow][col]
	local worldPos = tmpNode:getParent():convertToWorldSpace(ccp(tmpNode:getPosition()))
	local atBgPos = self.bgLayer:convertToNodeSpace(worldPos)	
	-- if not crazyTankGuideMgr:checkGuide(295) and ((tmpNode.mineType >= 7 and tmpNode.mineType <= 12) or tmpNode.mineType == 15) then
 	-- 	crazyTankGuideMgr:setGuideStepField(295, self.studyBtn)
    -- 	crazyTankGuideMgr:showGuide(295)
	-- end

	crazytankMineVoApi:tool(_type, row, col, function(reward)
		
		local showReward = function()
			if reward and next(reward) then
				self:playTreasureBoxLotteryRewardsAnim(reward, atBgPos.x, atBgPos.y)
			end
			self:refreshLayerReward()
		end

		if _type == 1 then --镐头
			local tmpNode = self.allBlockTb[realRow][col]

			local actionNode = CCNode:create()
			self.mapNode:addChild(actionNode, 1000)
			--镐头动画
			local pickSp = G_addSp3(actionNode, ccp( G_getPx(tmpNode) + 45, G_getPy(tmpNode) -20) , "crazytank_p34.png", {zorder = 50, scale = 0.8 * self.blockScale, anchorCcp = ccp(1, 0)})
		    pickSp:setRotation(25)

		    local rotaArr = CCArray:create()
		    rotaArr:addObject(CCRotateBy:create(0.1, -5))

	        rotaArr:addObject(CCCallFunc:create(function()
	        	tmpNode:bloodLoss(1)
		        tmpNode:isDie()
				local breakType = tmpNode:getBrokenType()

				local pic = nil
				if breakType == 1 then--岩石
					pic ="mining_borken1_"
				elseif breakType == 2 then --土
					pic ="mining_borken2_"
				end 
				if pic then
					local brokenSp = G_addSp3(actionNode, ccp( G_getPx(tmpNode), G_getPy(tmpNode)) , (pic.."1.png"), {zorder = 99, anchorCcp = ccp(0.5, 0.5), scale = self.blockScale})
				    local frameArr=CCArray:create()
				    for kk=1,8 do
				        local nameStr= pic..kk..".png"
				        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
				        frameArr:addObject(frame)
				    end

				    local animation=CCAnimation:createWithSpriteFrames(frameArr)
				    animation:setDelayPerUnit(0.1)

				    local arr = CCArray:create()
				    arr:addObject(CCAnimate:create(animation))
		            arr:addObject(CCCallFunc:create(function()
		            	brokenSp:setVisible(false)
		            end))			    
				    brokenSp:runAction(CCSequence:create(arr))

				    local tmpN = CCNode:create()
				    actionNode:addChild(tmpN)

				    local arr2 = CCArray:create()
				    arr2:addObject(CCDelayTime:create(0.25 ))
		            arr2:addObject(CCCallFunc:create(function()
		            	refreshFunc()
		            	moveFunc()
		            	swallsp:removeFromParentAndCleanup(true)
		            	showReward()
		            end))			    
				    tmpN:runAction(CCSequence:create(arr2))
				end

				pickSp:setVisible(false)
	        end))
		    
	        rotaArr:addObject(CCDelayTime:create(2))
	        rotaArr:addObject(CCCallFunc:create(function()
	        	actionNode:removeFromParentAndCleanup(true)
	        end))
		    pickSp:runAction(CCSequence:create(rotaArr))
		elseif _type == 2 then --炸弹
			local actionNode = CCNode:create()
			self.mapNode:addChild(actionNode, 1000)

			local bombFunc = function(tmpNode) --爆炸
				tmpNode:bloodLoss(2)
				local bombSp = G_addSp3(actionNode, ccp( G_getPx(tmpNode), G_getPy(tmpNode)) , "mining_bomb_1.png", {zorder = 99, anchorCcp = ccp(0.5, 0.5), scale = self.blockScale})
			    local frameArr=CCArray:create()
			    for kk=1,10 do
			        local nameStr= "mining_bomb_" .. kk .. ".png"
			        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
			        frameArr:addObject(frame)
			    end

			    local animation=CCAnimation:createWithSpriteFrames(frameArr)
			    animation:setDelayPerUnit(0.1)

			    local arr = CCArray:create()
			    arr:addObject(CCAnimate:create(animation))
	            arr:addObject(CCCallFunc:create(function()
	            	bombSp:setVisible(false)
	            end))			    
			    bombSp:runAction(CCSequence:create(arr))
			end

			local bombArr = self:getBombAreaData(realRow, col)

			local tmpNode = self.allBlockTb[realRow][col]
			--特效炸弹
			local bombSp = G_addSp3(actionNode, ccp( G_getPx(tmpNode), G_getPy(tmpNode)) , "crazytank_p35.png", {zorder = 50, scale = 0.7 * self.blockScale, anchorCcp = ccp(0.5, 0.5)})
		    
		    local moveArr = CCArray:create()
		    moveArr:addObject(CCMoveBy:create(0.14, ccp( 6, -3 )))
		    moveArr:addObject(CCMoveBy:create(0.14, ccp( -12, 0 )))
		    moveArr:addObject(CCMoveBy:create(0.14, ccp( 10, 3 )))
		    moveArr:addObject(CCMoveBy:create(0.14, ccp( -7, -7 )))
		    moveArr:addObject(CCMoveTo:create(0.14, ccp( G_getPx(tmpNode), G_getPy(tmpNode))))
	        moveArr:addObject(CCCallFunc:create(function()
	        	bombSp:setVisible(false)
	        end))
		    bombSp:runAction(CCSequence:create(moveArr))


		    local arr = CCArray:create()
		    arr:addObject(CCDelayTime:create(0.07 * 9 ))
	        arr:addObject(CCCallFunc:create(function()
	        	for _, node in pairs(bombArr) do --爆炸
	        		bombFunc(node)
	        	end
	        end))
	        arr:addObject(CCDelayTime:create( 0.4 ))
	        arr:addObject(CCCallFunc:create(function()
	        	refreshFunc()
	        	moveFunc()
	        	swallsp:removeFromParentAndCleanup(true)
	        	showReward()
	        end))
	        arr:addObject(CCDelayTime:create(2))
	        arr:addObject(CCCallFunc:create(function()
	        	actionNode:removeFromParentAndCleanup(true)
	        end))
		    actionNode:runAction(CCSequence:create(arr))

		elseif _type == 3 then --钻头
			local actionNode = CCNode:create()
			self.mapNode:addChild(actionNode, 1000)

			do --钻头动画
				local tmpNode = self.allBlockTb[(self.currentPageBegin + 3)][col]
				--特效
				local turnSp = G_addSp3(actionNode, ccp( G_getPx(tmpNode), G_getPy(tmpNode)) , "mining_turn_1.png", {zorder = 100, anchorCcp = ccp(0.5, 0.5), scale = self.blockScale})
			    local frameArr=CCArray:create()
			    for kk=1,12 do
			        local nameStr="mining_turn_"..kk..".png"
			        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
			        frameArr:addObject(frame)
			    end

			    local animation=CCAnimation:createWithSpriteFrames(frameArr)
			    animation:setDelayPerUnit(0.1)

			    local arr = CCArray:create()
			    arr:addObject(CCAnimate:create(animation))
	            arr:addObject(CCCallFunc:create(function()
	            	moveFunc()
	            end))

			    turnSp:runAction(CCSequence:create(arr))
			end

			do --爆炸
				local mapData = crazytankMineVoApi:getMapData()
				local currentPageEnd = self.currentPageEnd
				local currentPageBegin = self.currentPageBegin
				local brokenFunc = function(_row) --破裂
					local tmpNode = self.allBlockTb[_row][col] --破裂
					tmpNode:bloodLoss(2)
					local breakType = tmpNode:getBrokenType()

					local pic = nil
					if breakType == 0 then 
						return
					elseif breakType == 1 then--岩石
						pic ="mining_borken1_"
					else --土
						pic ="mining_borken2_"
					end 

					local brokenSp = G_addSp3(actionNode, ccp( G_getPx(tmpNode), G_getPy(tmpNode)) , (pic.."1.png"), {zorder = 99, anchorCcp = ccp(0.5, 0.5), scale = self.blockScale})
				    local frameArr=CCArray:create()
				    for kk=1,8 do
				        local nameStr= pic..kk..".png"
				        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
				        frameArr:addObject(frame)
				    end

				    local animation=CCAnimation:createWithSpriteFrames(frameArr)
				    animation:setDelayPerUnit(0.1)

				    local arr = CCArray:create()
				    arr:addObject(CCAnimate:create(animation))
		            arr:addObject(CCCallFunc:create(function()
		            	brokenSp:setVisible(false)
		            end))			    
				    brokenSp:runAction(CCSequence:create(arr))

				    local tmpN = CCNode:create()
				    brokenSp:addChild(tmpN)
				    local arr2 = CCArray:create()
				    arr2:addObject(CCDelayTime:create(0.4))
		            arr2:addObject(CCCallFunc:create(function()		            	
		            	tmpNode:isDie()
		            	--判断当前行的明暗
		            	for index, item in pairs(mapData) do
		            		if item.realRow == _row then --当前行
		            			local map = item.map --这一行数据
		            			local allRowNodeArr = self.allBlockTb[_row]
		            			for key, node in ipairs(allRowNodeArr) do
		            				local info = map[key]
		            				local blood = info[2] or 0
		            				local light = info[3] or 0

		            				if blood > 0 then
		            					if light == 1 then
		            						node:setLight()
		            					end
		            				else
		            					node:setVisible(false)
		            				end
		            			end

		            			break
		            		end
		            	end


		            end))			    
				    tmpN:runAction(CCSequence:create(arr2))
				end

				local bombFunc = function(_col) --爆炸
					local tmpNode = self.allBlockTb[currentPageEnd][_col] --破裂
					if tmpNode then
						tmpNode:bloodLoss(2)
						local bombSp = G_addSp3(actionNode, ccp( G_getPx(tmpNode), G_getPy(tmpNode)) , "mining_bomb_1.png", {zorder = 99, anchorCcp = ccp(0.5, 0.5), scale = self.blockScale})
					    local frameArr=CCArray:create()
					    for kk=1,10 do
					        local nameStr= "mining_bomb_" .. kk .. ".png"
					        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
					        frameArr:addObject(frame)
					    end

					    local animation=CCAnimation:createWithSpriteFrames(frameArr)
					    animation:setDelayPerUnit(0.1)

					    local arr = CCArray:create()
					    arr:addObject(CCAnimate:create(animation))
			            arr:addObject(CCCallFunc:create(function()
			            	bombSp:setVisible(false)
			            end))			    
					    bombSp:runAction(CCSequence:create(arr))


					    local tmpN = CCNode:create()
					    bombSp:addChild(tmpN)
					    local arr2 = CCArray:create()
					    arr2:addObject(CCDelayTime:create(0.4))
			            arr2:addObject(CCCallFunc:create(function()		            	
			            	tmpNode:isDie()
			            end))			    
					    tmpN:runAction(CCSequence:create(arr2))

					end
				end
	            local arr = CCArray:create()
	            brokenFunc(currentPageBegin)

	            for index = 1, 6 do
	            	local _row = currentPageBegin + index
	            	arr:addObject(CCDelayTime:create(0.1))
		            arr:addObject(CCCallFunc:create(function()
		            	brokenFunc(_row)
		            end))
	            end
	            arr:addObject(CCDelayTime:create(0.2))
	            arr:addObject(CCCallFunc:create(function()
	            	--左侧爆炸
	            	do
	            		bombFunc(col - 1)
	            	end
	            	--右侧爆炸
	            	do
	            		bombFunc(col + 1)
	            	end

	            end))
	            arr:addObject(CCDelayTime:create(1.1))
	            arr:addObject(CCCallFunc:create(function()
	            	refreshFunc()
	            	actionNode:removeFromParentAndCleanup(true)
	            	swallsp:removeFromParentAndCleanup(true)
	            	showReward()
	            end))

	            actionNode:runAction( CCSequence:create(arr))
			end
		end
	end)
end

--炸弹爆炸区域 上下左右各2格  斜向各1格
function crazytankMineDialog:getBombAreaData(row, col)
	local array = {}

	do --最上方
		local rowIndex = row - 2 
		if self.allBlockTb[rowIndex] and self.allBlockTb[rowIndex][col] then
			table.insert(array, self.allBlockTb[rowIndex][col])
		end
	end

	do --最下方
		local rowIndex = row + 2 
		if self.allBlockTb[rowIndex] and self.allBlockTb[rowIndex][col] then
			table.insert(array, self.allBlockTb[rowIndex][col])
		end
	end

	do--第二行
		local rowIndex = row - 1 
		local colBegin = col - 1
		local colEnd = col + 1

		if self.allBlockTb[rowIndex] then
			local rowArray = self.allBlockTb[rowIndex]
			for colIndex = colBegin, colEnd do
				if rowArray[colIndex] then
					table.insert(array, rowArray[colIndex])
				end
			end
		end
	end

	do--倒数第二行
		local rowIndex = row + 1 
		local colBegin = col - 1
		local colEnd = col + 1

		if self.allBlockTb[rowIndex] then
			local rowArray = self.allBlockTb[rowIndex]
			for colIndex = colBegin, colEnd do
				if rowArray[colIndex] then
					table.insert(array, rowArray[colIndex])
				end
			end
		end
	end

	do --中间
		local rowIndex = row
		local colBegin = col - 2
		local colEnd = col + 2

		if self.allBlockTb[rowIndex] then
			local rowArray = self.allBlockTb[rowIndex]
			for colIndex = colBegin, colEnd do
				if rowArray[colIndex] then
					table.insert(array, rowArray[colIndex])
				end
			end
		end
	end

	return array
end

--钻头要破坏的那列
function crazytankMineDialog:getDrillColData(colIndex)
	local array = {}

	for realRow = self.currentPageBegin, self.currentPageEnd do
		local rolTb = self.allBlockTb[realRow]
		table.insert(array, rolTb[colIndex])

		if realRow == self.currentPageEnd then
			local beforeIndex = colIndex - 1
			local nextIndex = colIndex + 1

			if rolTb[beforeIndex] then
				table.insert(array, rolTb[beforeIndex])
			end
			if rolTb[nextIndex] then
				table.insert(array, rolTb[nextIndex])
			end
		end
	end

	return array
end

--隐藏格子上标记
function crazytankMineDialog:hideBlockFlag()
	for realRow, rolTb in pairs(self.allBlockTb) do
		for col, block in pairs(rolTb) do
			block:hideGreen()
			block:hideRed()
		end
	end
end

--设置选中标志
function crazytankMineDialog:setSelectFlag(x, y, selectProp)
	for realRow = self.currentPageBegin, self.currentPageEnd do
		local rolTb = self.allBlockTb[realRow]
		for col, block in pairs(rolTb) do
			local rect = block.blockSp:boundingBox()
			local point = block.blockSp:getParent():convertToNodeSpace(ccp(x, y))
			if rect:containsPoint(point) then

				if self.selectPropIdx == 1 then --镐头 单个
					if block:isUsePickaxe() then
						block:showGreen()
					else
						block:showRed()
						if selectProp then
							selectProp.noSp:setVisible(true)
						end
					end

				else 
					local tmpList = nil

					if self.selectPropIdx == 3 then --钻头
						tmpList = self:getDrillColData(col)
					else --炸弹 附近
						tmpList = self:getBombAreaData(realRow, col)
					end
					if block:isUseDrillOrBomb() then
						for _, tmpB in pairs(tmpList) do
							tmpB:showGreen()
						end
					else
						for _, tmpB in pairs(tmpList) do
							tmpB:showRed()
						end	
						if selectProp then
							selectProp.noSp:setVisible(true)	
						end				
					end					
				end

				break
			end
		end
	end
end

--刷新资源
function crazytankMineDialog:refreshRes()
	-- self.diamondNum = crazytankMineVoApi:getPropNum("p38")
	-- self.goldNum =  crazytankMineVoApi:getPropNum("p33") --金矿
	-- self.silverNum =  crazytankMineVoApi:getPropNum("p32") --银矿

	-- local resTag = 100
	-- local oldNode = self.bigBg:getChildByTag(resTag)
	-- if oldNode then
	-- 	oldNode:removeFromParentAndCleanup(true)
	-- end
	-- local resNode = CCNode:create()
	-- self.bigBg:addChild(resNode)
	-- resNode:setTag(resTag)
	-- resNode:setPosition( G_getW(self.bigBg) * 0.5, G_getH(self.bigBg))

    -- local fontSize = 20
    -- local resW, resH = 90, 32
    -- local spx, rvx = 0, resW * 0.5
    -- --钻石
    -- local pos1 = ccp(-235, -30)

    -- local diamondBg = G_addScale9Sp2(resNode, pos1, "crazytank_kuang5.png", CCRect(4, 4, 2, 2), CCSizeMake(resW, resH), {anchorCcp = Anchor.MiddleCenter})
    -- local diamondSp = G_addSp3(diamondBg, ccp(spx, resH * 0.5), "crazytank_p38.png", { scale = 0.35, anchorCcp = ccp(0.5, 0.5)})
    -- self.diamondNumLb = G_addLb(diamondBg, ccp(rvx, resH * 0.5), FormatNumber(self.diamondNum), fontSize, 
    --                 {anchorCcp = ccp(0.5, 0.5), bold = true, fColor = G_ColorWhite })
    -- --金矿
    -- local pos2 = ccp(pos1.x + 120, pos1.y)

    -- local goldBg = G_addScale9Sp2(resNode, pos2, "crazytank_kuang5.png", CCRect(4, 4, 2, 2), CCSizeMake(resW, resH), {anchorCcp = Anchor.MiddleCenter})
    -- local goldSp = G_addSp3(goldBg, ccp(spx, resH * 0.5), "crazytank_p33.png", { scale = 0.38, anchorCcp = ccp(0.5, 0.5)})
    -- self.goldNumLb = G_addLb(goldBg, ccp(rvx, resH * 0.5), FormatNumber(self.goldNum), fontSize, 
    --             {anchorCcp = ccp(0.5, 0.5), bold = true, fColor = G_ColorWhite })
    -- --银矿
    -- local pos3 = ccp(pos2.x + 120, pos2.y)

    -- local silverBg = G_addScale9Sp2(resNode, pos3, "crazytank_kuang5.png", CCRect(4, 4, 2, 2), CCSizeMake(resW, resH), {anchorCcp = Anchor.MiddleCenter})
    -- local silverSp = G_addSp3(silverBg, ccp(spx, resH * 0.5), "crazytank_p32.png", {scale = 0.38, anchorCcp = ccp(0.5, 0.5)})
    -- self.silverNumLb = G_addLb(silverBg, ccp(rvx, resH * 0.5), FormatNumber(self.silverNum), fontSize, 
    --             {anchorCcp = ccp(0.5, 0.5), bold = true, fColor = G_ColorWhite })

end


--镐头上倒计时
function crazytankMineDialog:refreshPickaxeTime()
	if self.pickaxeTimeLb then
		local num = crazytankMineVoApi:getPropNum("p34")
		local max = crazytankMineVoApi:getPickaxeMax()

		if num < max then
			local timeStr, timeNum = crazytankMineVoApi:getGTLeftTime()
			self.pickaxeTimeLb:setString(timeStr)
			self.pickaxeTimeLb:setVisible(true)
			if timeNum <= 0 and not self.isGeting then
				self.isGeting = true
				crazytankMineVoApi:get(function()
					--刷新下
					self:refreshPickaxeNum()

					self.isGeting = nil
				end)
			end
		else
			self.pickaxeTimeLb:setVisible(false)
		end
	end
end

function crazytankMineDialog:tick()
	self:refreshPickaxeTime()
	-- self:refreshTime()
	-- self:refreshUnderStudyInfo()
end

--镐头数量
function crazytankMineDialog:refreshPickaxeNum()
	local num = crazytankMineVoApi:getPropNum("p34")
	local max = crazytankMineVoApi:getPickaxeMax()

	self.pickaxeLb:setString( FormatNumber(num) .. "/" .. FormatNumber(max) )

	if self.propBtnTb and self.propBtnTb[1] then
		self.propBtnTb[1].num = num
		self.propBtnTb[1].lb:setString(num)
	end
end

--刷新线
function crazytankMineDialog:refreshCurrentLine( setPos )
    --如果1-6米内，有一行的方格全都在暗处，则深度线的位置在此行正上方
    --如果1-6米内没有一行的方格全都处于暗处，则深度线位置在7m正上方
    local currentDepth = crazytankMineVoApi:getCurrentDepth()
    if not self.lineSp then
		-- local linePos = ccp(G_getW(self.bigBg) * 0.5, 100)
		-- local linePos = ccp(G_getW(self.bigBg) * 0.5, 300)
	    local lineSp = G_addSp3(self.bigBg, ccp(G_getW(self.bigBg) * 0.5,0), "mining_depth_line.png", { childNum = 10, anchorCcp = ccp(0.5, 75 / 106)})
		
		-- self.lineLb = G_addLb(lineSp, ccp(G_getW(lineSp, true) * 0.5, G_getH(lineSp) * 0.5 + 40), " ", G_getLS(20,18), 
	                    -- {anchorCcp = ccp(0.5, 0.5), zorder = 1, bold = true, fColor = G_ColorWhite })
		self.lineSp = lineSp

		--两个轮子
		G_addSp3(lineSp, ccp( 20, G_getH(lineSp) * 0.5 + 15), "mining_gear.png", {  anchorCcp = ccp(0.5, 0.5)})
		G_addSp3(lineSp, ccp( G_getW(lineSp) - 20, G_getH(lineSp) * 0.5  + 15), "mining_gear.png", {  anchorCcp = ccp(0.5, 0.5)})

    end

    -- local currentStr = getlocal("ac_mining_current_depth", {currentDepth})
    -- self.lineLb:setString(currentStr)

    if setPos then
		local py = G_getPy(self.bottomBg) + G_getH(self.bottomBg) - (G_iphoneType_4 and 24 or 30) + self.blockSize --第六和第七夹缝的坐标

		if currentDepth < 6 and currentDepth >= 0 then
			self.lineSp:setPositionY(py + (6 - currentDepth) * self.blockSize)
		else --固定第七行上
			self.lineSp:setPositionY(py)
		end
    end
end

--地图7行6列
function crazytankMineDialog:refreshMap()

	if not self.mapBg then
		local mapBgPos = ccp(G_getW(self.bigBg) * 0.5, G_getH(self.bigBg) - 342)
		if not G_isIphone5() and not G_iphoneType_4 then
			mapBgPos.y = mapBgPos.y + 180
		end
		local mapHeight = G_iphoneType_4 and 454 or 630

		if G_getIphoneType() == G_iphoneX then
			mapBgPos = ccp(G_getW(self.bigBg) * 0.5, G_getH(self.bigBg) - 342)
		end

	    self.mapBg = G_addScale9Sp2(self.bigBg, mapBgPos, "comBlackMask.png", CCRect(3, 3, 1, 1), 
	    			CCSizeMake(550 , mapHeight),
	                {anchorCcp=ccp(0.5, 1), opacity = 150} )

	    local clipper = CCClippingNode:create()
	    clipper:setContentSize(CCSizeMake(G_getW(self.mapBg), G_getH(self.mapBg)))
	    clipper:setAnchorPoint(ccp(0.5, 0.5))
	    clipper:setPosition(G_getW(self.mapBg) / 2, G_getH(self.mapBg) / 2)
	    clipper:setStencil(CCDrawNode:getAPolygon(clipper:getContentSize(), 1, 1))
	    self.mapBg:addChild(clipper)
	    self.clipper = clipper


	    G_addSp_noPlist(self.clipper, "public/shipFormation/mining_scrollbg.jpg", ccp( 0, G_getH(self.mapBg)), {anchorCcp=ccp(0, 1)})

	    self.mapNode = CCNode:create()
	    self.clipper:addChild(self.mapNode)
	    self.mapNode:setPosition(0, G_getH(self.mapBg))
		local mask = G_addSp_noPlist(self.clipper, "public/shipFormation/crazytank_mine_mask.png", ccp(0,0), { childNum = 5, anchorCcp=ccp(0,0)})
		G_addSp_noPlist(self.clipper, "public/shipFormation/mining_belowbg.jpg", ccp( G_getW(self.bgLayer) * 0.5,0), {anchorCcp=ccp(0.5, 1)})
	end

    local mapData, currentPageBegin, currentPageEnd = crazytankMineVoApi:getMapData()
    self.currentPageBegin = currentPageBegin
    self.currentPageEnd = currentPageEnd


    if self.oldPageBegin and self.oldPageBegin ~= self.currentPageBegin then
    	local offset = self.currentPageBegin - self.oldPageBegin --删掉的数据
    	self.cacheMap = self.cacheMap or {}
    	for index = 1, offset do
    		local serverDeleteItem = self.oldMapData[index]
    		table.insert(self.cacheMap, serverDeleteItem)
    	end
    end
    self.oldPageBegin = nil
    self.oldMapData = nil


    if self.cacheMap and next(self.cacheMap) then --把服务器删的数据加回来
    	local newMapData = G_clone(self.cacheMap)
    	for _, item in ipairs(mapData) do
    		table.insert(newMapData, item)
    	end
    	mapData = newMapData 

    end

    local mineBlock = G_requireLua("game/scene/gamedialog/crazytank/mine/crazytankMineBlock")

    local originX = (G_getW(self.mapBg) - self.blockSize * 6) * 0.5 + self.blockSize * 0.5
    local originY =  self.originY
    local beginX = nil
    local beginY = originY

    -- dump(mapData, "mapData ===> ", 10)

	if self.allBlockTb and next(self.allBlockTb) then
		for _, arr in pairs(self.allBlockTb) do
			for __, node in pairs(arr) do
				if node and not tolua.isnull(node) then
					node:removeFromParentAndCleanup(true)
				end
			end
		end
	end
	self.allBlockTb = {}

	local createBegin = currentPageBegin - 7 --超过这里需要创建

    local maxNum = SizeOfTable(mapData)
    for key, value in ipairs(mapData) do
    	beginX = originX
    	local realRow = value.realRow
    	if realRow >= createBegin then
	    	local map = value.map --这一行数据

	    	self.allBlockTb[realRow] = self.allBlockTb[realRow] or {}
	    	for colIndex = 1, 6 do
	    		local blockData = map[colIndex]
	    		local mineType = tonumber( (blockData[1] or 0) ) --矿类型id
	    		local bloodNum = tonumber( (blockData[2] or 0) ) --血量
	    		local isLight = blockData[3] --是否为亮  空为不亮

				local blockNode = mineBlock:create(mineType, bloodNum, isLight)
				self.mapNode:addChild(blockNode)
				blockNode:setPosition(ccp(beginX, beginY))

				self.allBlockTb[realRow][colIndex] = blockNode

				beginX = beginX + self.blockSize
	    	end
    	end

    	beginY = beginY - self.blockOffsetY
    end
end

--挖掘的道具
function crazytankMineDialog:refreshExcavateProp()
	if self.propBtnTb and next(self.propBtnTb) then
		for _, value in pairs(self.propBtnTb) do
			if value.btn then
				value.btn:removeFromParentAndCleanup(true)
			end
			if value.icon then
				value.icon:removeFromParentAndCleanup(true)
			end
		end
	end

	self.propBtnTb = {}

	local scale = 0.7
	local pickaxeNum = crazytankMineVoApi:getPropNum("p34")
	local bombNum = crazytankMineVoApi:getPropNum("p35")
	local drillNum = crazytankMineVoApi:getPropNum("p36")

	--镐头
	local py = 37
	if not G_isIphone5() then
		py = py + 180
	end

	if G_getIphoneType() == G_iphoneX then
		py = 37
	end

	local centerX = G_getW(self.bigBg) * 0.5
	local pickaxeBtn = G_addSp3(self.bigBg, ccp(centerX,py), "mining_propbg1.png", { childNum = 1,anchorCcp = ccp(0.5, 0.5) }  )
	local pickaxeIconPos = ccp( G_getPx(pickaxeBtn), G_getPy(pickaxeBtn) + 5)
	local pickaxeIcon = G_addSp3(self.bigBg, pickaxeIconPos, "crazytank_p34.png", { childNum = 1, scale = scale, anchorCcp = ccp(0.5, 0.5) }  )
	
	local pickaxeLb = G_addLb(pickaxeIcon, ccp(G_getW(pickaxeIcon, true) * 0.5 + 15 , 25 ), pickaxeNum, G_getLS(18,18), 
                    		{ scale = 1/scale, anchorCcp = ccp(0.5, 1), fColor = nil })

	local pickaxeNoSp = G_addSp3(pickaxeIcon, 
							ccp(G_getW(pickaxeIcon, true) * 0.5 + 15 , G_getH(pickaxeIcon, true) * 0.5 + 10 ) , 
							"mining_flag_no.png", { anchorCcp = ccp(0.5, 0.5) }  )
	pickaxeNoSp:setVisible(false)
	local pickaxeSelectSp = G_addSp3(pickaxeBtn, 
						ccp(G_getW(pickaxeBtn, true) * 0.5 , G_getH(pickaxeBtn) * 0.5) , 
						"mining_propbg1_select.png", { anchorCcp = ccp(0.5, 0.5) }  )
	pickaxeSelectSp:setVisible(false)
	self.propBtnTb[1] = {} --镐头
	self.propBtnTb[1].btn = pickaxeBtn
	self.propBtnTb[1].icon = pickaxeIcon
	self.propBtnTb[1].lb = pickaxeLb
	self.propBtnTb[1].pos = pickaxeIconPos
	self.propBtnTb[1].noSp = pickaxeNoSp
	self.propBtnTb[1].selectSp = pickaxeSelectSp
	self.propBtnTb[1].num = pickaxeNum

	local drillBtn = G_addSp3(self.bigBg, ccp(centerX - 120 ,py), "mining_propbg2.png", { childNum = 1,anchorCcp = ccp(0.5, 0.5) }  )
	local drillIconPos = ccp( G_getPx(drillBtn), G_getPy(drillBtn) + 5)
	local drillIcon = G_addSp3(self.bigBg, drillIconPos, "crazytank_p36.png", { childNum = 1, scale = scale, anchorCcp = ccp(0.5, 0.5) }  )
	
	local drillLb = G_addLb(drillIcon, ccp(G_getW(drillIcon, true) * 0.5 + 15 , 25), drillNum, G_getLS(18,18), 
                    		{scale = 1/scale, anchorCcp = ccp(0.5, 1), fColor = nil })
	local drillNoSp = G_addSp3(drillIcon, 
							ccp(G_getW(drillIcon, true) * 0.5 + 15 , G_getH(drillIcon, true) * 0.5 + 10 ) , 
							"mining_flag_no.png", { anchorCcp = ccp(0.5, 0.5) }  )
	drillNoSp:setVisible(false)
	local drillSelectSp = G_addSp3(drillBtn, 
						ccp(G_getW(drillBtn) * 0.5 , G_getH(drillBtn) * 0.5) , 
						"mining_propbg2_select.png", { anchorCcp = ccp(0.5, 0.5) }  )
	drillSelectSp:setVisible(false)
	self.propBtnTb[3] = {} --钻头
	self.propBtnTb[3].btn = drillBtn
	self.propBtnTb[3].icon = drillIcon
	self.propBtnTb[3].lb = drillLb
	self.propBtnTb[3].pos = drillIconPos
	self.propBtnTb[3].noSp = drillNoSp
	self.propBtnTb[3].selectSp = drillSelectSp
	self.propBtnTb[3].num = drillNum

	local bombBtn = G_addSp3(self.bigBg, ccp(centerX + 120,py), "mining_propbg2.png", { childNum = 1,anchorCcp = ccp(0.5, 0.5) }  )
	local bombIconPos = ccp( G_getPx(bombBtn), G_getPy(bombBtn) + 5)
	local bombIcon = G_addSp3(self.bigBg, bombIconPos, "crazytank_p35.png", { childNum = 1, scale = scale, anchorCcp = ccp(0.5, 0.5) }  )
	
	local bombLb = G_addLb(bombIcon, ccp(G_getW(bombIcon, true) * 0.5 + 15 , 25), bombNum, G_getLS(18,18), 
                    		{scale = 1/scale, anchorCcp = ccp(0.5, 1), fColor = nil })
	local bombNoSp = G_addSp3(bombIcon, 
							ccp(G_getW(bombIcon, true) * 0.5 + 15 , G_getH(bombIcon, true) * 0.5+ 10 )  , 
							"mining_flag_no.png", { anchorCcp = ccp(0.5, 0.5) }  )
	bombNoSp:setVisible(false)
	local bombSelectSp = G_addSp3(bombBtn, 
						ccp(G_getW(bombBtn) * 0.5 , G_getH(bombBtn) * 0.5) , 
						"mining_propbg2_select.png", { anchorCcp = ccp(0.5, 0.5) }  )
	bombSelectSp:setVisible(false)
	self.propBtnTb[2] = {} --炸弹
	self.propBtnTb[2].btn = bombBtn
	self.propBtnTb[2].icon = bombIcon
	self.propBtnTb[2].lb = bombLb
	self.propBtnTb[2].pos = bombIconPos
	self.propBtnTb[2].noSp = bombNoSp
	self.propBtnTb[2].selectSp = bombSelectSp
	self.propBtnTb[2].num = bombNum

	self:showBtnSelectSp()
end

function crazytankMineDialog:playTreasureBoxLotteryRewardsAnim(rewards, startPosX, startPosY)
    local rewardList = FormatItem(rewards)

    local flyList = {}
    local popList = {}
    for _, item in pairs(rewardList) do
    	if item.key == "p38" or item.key == "p33" or item.key == "p32" then
    		table.insert(flyList, item)
    	else
    		table.insert(popList, item)
    	end
    end

    if next(flyList) then
    	math.randomseed(string.sub(string.reverse(tostring(os.time())), 1, 7))
	    for k, v in pairs(flyList) do
	        self:randomRewardJump(v.num, v.type, v.key, startPosX, startPosY)
	    end

	    local arr = CCArray:create()
	    arr:addObject(CCDelayTime:create(0.8))
	    arr:addObject(CCCallFunc:create(function (...)
	    	self:refreshRes() --金矿 银行 金币
	    end))
	    self.bgLayer:runAction(CCSequence:create(arr))
    end

    if next(popList) then
    	local newrewards = G_clone(rewards)
    	newrewards.ct = newrewards.ct or {}
    	newrewards.ct["p38"] = nil
    	newrewards.ct["p33"] = nil
    	newrewards.ct["p32"] = nil

    	FormatItem2(newrewards, false, true)
    end
end

function crazytankMineDialog:randomRewardJump(rnum, rtype, rkey, startPosX, startPosY)
    local inum, imax = 1, 5
    local narr = {1, 2, 3} --拆分奖励数量

    for k, v in pairs(narr) do
        -- self:doCoinAnim( rtype, rkey, startPosX, startPosY, k)
    end
end


function crazytankMineDialog:doCoinAnim( rtype, rkey, startPosX, startPosY, index)

    local ry = {-10, -5, 0, 5, 10}
    local rposy = 15 + ry[math.random(1, #ry)]
    local rx1 = math.random(20, 50)
    local rx2 = math.random(20, 50)

    local destPos1 = ccp(startPosX, startPosY + rposy)
    local destPos2 = ccp(destPos1.x - rx1, destPos1.y)
    local destPos3 = ccp(destPos1.x + rx2, destPos1.y)


    local targetNode = nil
    if "p38" == rkey then
    	targetNode = self.diamondNumLb
    elseif "p33" == rkey then
    	targetNode = self.goldNumLb
    elseif "p32" == rkey then
    	targetNode = self.silverNumLb
    end
    local worldPos = targetNode:getParent():convertToWorldSpace(ccp(targetNode:getPosition()))
    local endPos = self.bgLayer:convertToNodeSpace(worldPos)
    endPos = ccp(endPos.x - 40, endPos.y)

    local rpic = string.format("crazytank_%s.png", rkey)
    local ricon = G_addSp3(self.bgLayer, destPos3, rpic, {anchorCcp = Anchor.MiddleCenter, zorder = 6, opacity = 255})
    if index == 1 then
    	ricon:setScale(0.45)
    elseif index == 2 then
    	ricon:setScale(0.4)
    else
    	ricon:setScale(0.3)
    end

    local arr = CCArray:create()
    local ccDelay = CCDelayTime:create(math.random() * 0.4)
    arr:addObject(ccDelay)
    arr:addObject(CCEaseSineInOut:create(CCMoveTo:create(15/30, endPos)))

    arr:addObject(CCFadeOut:create(0.1))
    arr:addObject(CCCallFunc:create(function (...)

        ricon:removeFromParentAndCleanup(true)

        do
		    local lightSp = G_addSp3(self.bgLayer, endPos, "crazymine_coinffect1.png", {anchorCcp = ccp(0.5, 0.5), zorder = 10, opacity = 255})

	        local spcArr = CCArray:create()
	        for index = 1, 7 do
	            local nameStr = "crazymine_coinffect"..index..".png"
	            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
	            spcArr:addObject(frame)
	        end
	        local animation = CCAnimation:createWithSpriteFrames(spcArr)
	        animation:setDelayPerUnit(0.08)
	        local animate = CCAnimate:create(animation)

		    local arr = CCArray:create()
		    arr:addObject(animate)
		    arr:addObject(CCCallFunc:create(function (...)
		        lightSp:removeFromParentAndCleanup(true)

		    end))
		    lightSp:runAction(CCSequence:create(arr))
        end

    end))
    ricon:runAction(CCSequence:create(arr))

end

function crazytankMineDialog:refreshRedpoint()
	-- local flag = crazytankMineVoApi:isHasSkillCanStudyOrUpgrade()
	-- local studyRedpointSp = tolua.cast(self.studyRedpointSp, "CCSprite")
    -- if flag then
    --     if studyRedpointSp and tolua.cast(studyRedpointSp, "CCSprite") then
    --         studyRedpointSp:setVisible(true)
    --     else
    --         studyRedpointSp = G_addSp3(self.studyBtn, ccp(72, 72), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5), noTouch = true})
    --         self.studyRedpointSp = studyRedpointSp
    --     end
    -- else
    --     if studyRedpointSp and tolua.cast(studyRedpointSp, "CCSprite") then
    --         studyRedpointSp:setVisible(false)
    --     end
    -- end
end

function crazytankMineDialog:doSendOnClose()
    eventDispatcher:dispatchEvent("shipFormation.ChangeGem",{type = "refreshRed"})
end

function crazytankMineDialog:showUnderStudyInfo()
	self:removeUnderStudyInfo()

	-- self.studyRoomLb:setVisible(false)

	local studyData = crazytankMineVoApi:getVo().studyData
    local skillID = crazytankMineVoApi:getUnderStudySkillID()
    local tmId = string.format("t%d", skillID)
    self.cdTime = 0
    if studyData.tm and studyData.tm[tmId] and base.serverTime < studyData.tm[tmId] then
        self.cdTime = studyData.tm[tmId]
    end

    local panelSize = CCSizeMake(G_SW - 60, 1)
    self.underStudyPanel = CCNode:create()
    self.underStudyPanel:setContentSize(panelSize)
    self.underStudyPanel:setAnchorPoint(ccp(0.5, 1))
    self.underStudyPanel:setPosition(ccp(G_SW * 0.5, G_getH(self.bigBg) - 210))
    self.bigBg:addChild(self.underStudyPanel, 3)

    local name, color = crazytankMineVoApi:getSkillNameAndColor(skillID, "tree")
    local colorTb = {G_ColorWhite, color}
    local skillNameLb, lbHeight = G_addRichLabel(self.underStudyPanel, ccp(panelSize.width * 0.5, panelSize.height), getlocal("crazytank_skill_understudy", {name}), {anchorCcp = ccp(0.5, 1), color = colorTb, fw = panelSize.width - 60, ft = G_getLS(24, 22), kAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop})

    local clockSp = G_addSp3(self.underStudyPanel, ccp(0, 0), "crazywks_clock.png", {anchorCcp = ccp(0,0.5),scale = 1.35,noTouch=true})
    local studyTimeLb = G_addLb(self.underStudyPanel, ccp(0, 0), GetTimeStrForFleetSlot(self.cdTime - base.serverTime), G_getLS(22, 18), {anchorCcp = ccp(0, 0.5), fColor = G_ColorWhite })
    local width = G_getW(clockSp, true) + G_getW(studyTimeLb)
    G_setP(clockSp, ccp(panelSize.width * 0.5 - width * 0.5, G_getPy(skillNameLb) - lbHeight - 18))
    G_setP(studyTimeLb, ccp(G_getPx(clockSp) + G_getW(clockSp, true), G_getPy(clockSp)))
    self.studyTimeLb = studyTimeLb
end

function crazytankMineDialog:removeUnderStudyInfo()
	if self.underStudyPanel and tolua.cast(self.underStudyPanel, "CCNode") then
		self.underStudyPanel:removeFromParentAndCleanup(true)
		self.underStudyPanel = nil
    	self.studyTimeLb = nil
    	self.cdTime = 0
	end
	-- self.studyRoomLb:setVisible(true)
end

function crazytankMineDialog:refreshUnderStudyInfo()
	if self.underStudyPanel and tolua.cast(self.underStudyPanel, "CCNode") then
        if self.cdTime > base.serverTime then
            self.studyTimeLb:setString(GetTimeStrForFleetSlot(self.cdTime - base.serverTime))
        else
            if self.cdTime > 0 and self.cdTime <= base.serverTime then
            	local showFlag = crazytankMineVoApi:isStudyDialogShow()
            	if showFlag then
            		self:removeUnderStudyInfo()
        		else
            		local function requestCallback()
	                    crazytankMineVoApi:checkSkillStudyFinishedShow(self.layerNum  + 2)
	                    self:removeUnderStudyInfo()
	                end
	                crazytankMineVoApi:get(requestCallback)
            	end

            	self.cdTime = 0
            end
        end
    end
end

return crazytankMineDialog