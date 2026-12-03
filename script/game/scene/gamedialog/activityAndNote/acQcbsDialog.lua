--七彩宝石
acQcbsDialog = commonDialog:new()

function acQcbsDialog:ctor(layerNum)
    G_addResource8888(function()
        spriteController:addPlist("public/acQcbs/acQcbs_imgsv1.plist")
        spriteController:addTexture("public/acQcbs/acQcbs_imgsv1.png")
        spriteController:addPlist("public/acQcbs/acQcbs_animv1.plist")
        spriteController:addTexture("public/acQcbs/acQcbs_animv1.png")
    end)
	G_ap("public/acQcbs/acQcbs")
	
    self.layerNum = layerNum
end

function acQcbsDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	G_ap("public/acQcbs/acQcbs")
	G_ap("public/acQcbsV2/acQcbsV2")
	G_ap("public/acQcbsV2/acQcbsV2Effect")
	G_ap("public/acBbw/acBbwImages2021")
    return nc
end

function acQcbsDialog:initTableView()
	acQcbsVoApi:sendRequest("get", {}, function ( ... )   
		self.panelLineBg:setVisible(false)

		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

		self.vo = acQcbsVoApi:getVo()
		local timeStr = acQcbsVoApi:getTimeStr()
		self.timeLb = G_addLb(self.bgLayer, ccp(G_SW * 0.5, G_SH - 180), timeStr, 18, {anchorCcp = ccp(0.5,0.5), zorder = 3})

		
		local tabTb = {
			{tabText = getlocal("activity_qcbs_tab1")},
			{tabText = getlocal("activity_qcbs_tab2")},
			{tabText = getlocal("activity_qcbs_tab3")},
		}
		local infoNum = 5
		if self.vo.appear == 2 then
			tabTb= {
				{tabText = getlocal("activity_qcbs_tab1_v" .. self.vo.appear)},
				{tabText = getlocal("activity_qcbs_tab2_v" .. self.vo.appear)},
				{tabText = getlocal("activity_qcbs_tab3")},
			}	
			infoNum = 4
		end

		--规则说明
		local infoArr = {
			"ac_qcbs_info", --version 1
			"ac_qcbs_v2_info",
		}
		G_addInfoBtn(self.bgLayer,self.layerNum,ccp(G_SW-60,G_SH-200),infoNum,infoArr[self.vo.appear],{anchorCcp=ccp(0.5,0.5)})

		local pos = 0
		local widthSc = 1
		local heightSc = 1
		if self.vo.acCfg.isRankList == 0 then
			widthSc = 1.5
			pos = 18
			table.remove(tabTb,3)
		end
		local size = SizeOfTable(tabTb)
		self.tabIdx = 0
		local function tabClick(idx)
			if idx == self.tabIdx then
				do return end
			end
			
			self.tabIdx = idx
			self:refreshTimeLb()
			for k = 1, size do
				local tabLayer = self["tabLayer"..k]
				if k == self.tabIdx then
					if not tabLayer then
						tabLayer = self["initTabLayer"..k](self)
						self.bgLayer:addChild(tabLayer)
					end
					tabLayer:setVisible(true)
					tabLayer:setPositionX(0)
					self["tabLayer"..k] = tabLayer
				else
					if tabLayer then
						tabLayer:setVisible(false)
						tabLayer:setPositionX(9999)
					end
				end
			end
		end
		local multiTab = G_createMultiTabbed(tabTb, tabClick, "tabBtnSmall.png", "tabBtnSmall_Selected.png", 10,nil,{widthSc = widthSc,heightSc = heightSc})
		multiTab:setTabTouchPriority(-(self.layerNum - 1) * 20 - 4)
		multiTab:setTabPosition(pos, G_SH - 160)
		multiTab:setParent(self.bgLayer, 2)
		self.multiTab = multiTab
		self.multiTab:tabClick(1)

		self.jumpListener = function (event, data)
			if data.tabIdx then
				self.multiTab:tabClick(data.tabIdx)
			end
		end
		eventDispatcher:addEventListener("qcbs.jump", self.jumpListener)

		self.overDayEventListener = function ( ... )

			acQcbsVoApi:sendRequest("get", {}, function ( ... )
				if self.dropActionTv and tolua.cast(self.dropActionTv, "CCTableView") then
					self.dropActionTv:reloadData()
				end
			end)
	
		end
		eventDispatcher:addEventListener("overADay", self.overDayEventListener)

		self.refreshListener = function ( ... )
			if self.fragComposeTv and tolua.cast(self.fragComposeTv, "CCTableView") then
				self.fragComposeTv:reloadData()
			end
			self:tick()
		end
		eventDispatcher:addEventListener("qcbs.refresh", self.refreshListener)

		self:tick()
	end)
end
function acQcbsDialog:initTabLayer1()
	local vo = acQcbsVoApi:getVo()
	if vo.appear then 
		if self["initTabLayer1_v" ..vo.appear] then
			local tabLayer = self["initTabLayer1_v" ..vo.appear](self)
			local contentLayer = CCNode:create()
			contentLayer:setContentSize(CCSizeMake(G_SW, 745))
			contentLayer:setAnchorPoint(ccp(0.5,1))
			contentLayer:setPosition(ccp(G_SW * 0.5, G_getH(tabLayer) - 392))
			tabLayer:addChild(contentLayer, 2)

			local img = "ac_qcbs_exchange.png"
			if vo.appear == 2 then
				img = "ac_qcbs_v2_dh.png"
			end
			--交换入口
			local dealBtn = G_addBtn(contentLayer,self.layerNum,ccp(G_SW-78,880),"",img,img,
			function ( ... )
					acQcbsVoApi:sendRequest("get", {}, 
					function ( ... )
						if acQcbsVoApi:hasUnCompletedTradeCanGet() then
							local myTrade = acQcbsVoApi:getMyTrade()
							acQcbsVoApi:showUncompleteTradeRewardSmallDialog(myTrade, function ( ... )
							end, self.layerNum + 1)
							do return end
						end
						if not allianceVoApi:isHasAlliance() then
							require "luascript/script/componet/joinAllianceFirstSmallDialog"
							local sDialog = joinAllianceFirstSmallDialog:new()
							sDialog:init(self.layerNum + 1)
							do return end
						end
						acQcbsVoApi:showTradeListSmallDialog(self.layerNum + 1)
					end)
			end,{anchorCcp=ccp(0.5,0.5)})
			self.dealBtn = dealBtn

			--合成记录
			local logBtn = G_addBtn(contentLayer,self.layerNum, ccp(78, 890),"","ac_qcbs_log.png","ac_qcbs_log.png",
			function ( ... )
				acQcbsVoApi:sendRequest("getlog", {}, 
				function (args)
					local logList = {}
					if args and args.logList then
						logList = args.logList
					end
					if not logList or type(logList) ~= "table" or #logList == 0 then
						local vo = acQcbsVoApi:getAcVo()
						local str = getlocal("activity_qcbs_noLog")
						if vo.appear > 1 then
							str = getlocal("activity_qcbs_noLog_v" .. vo.appear)
						end
					G_showTipsDialog(str)
					do return end
					end

					local record = {}
					for k, v in pairs(logList) do
						local reward = {}
						for m, n in pairs(v[2]) do
							local rList = FormatItem(n)
							for rk, rv in pairs(rList) do
								table.insert(reward, rv)
							end
						end
						local colorTb={nil, G_ColorYellowPro, nil}
						local vo = acQcbsVoApi:getAcVo()
						local desc = getlocal("activity_qcbs_logTitle", {v[1]})
						if vo.appear > 1 then
							desc = getlocal("activity_qcbs_logTitle_v" ..vo.appear, {v[1]})
						end
						table.insert(record, {award = reward, time = v[3], desc = desc, colorTb = colorTb})
					end
					local function sortFunc(a,b)
						if a and b and a.time and b.time then
							return tonumber(a.time) > tonumber(b.time)
						end
					end
					table.sort(record, sortFunc)
					local function confirmHandler()
					end
					require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
					local vo = acQcbsVoApi:getAcVo()
					local str = getlocal("activity_qcbs_composeLog")
					if vo.appear > 1 then
						str = getlocal("activity_qcbs_composeLog_v" .. vo.appear)
					end
					acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png", CCSizeMake(550, G_SH - 300), CCRect(130, 50, 1, 1), str, record, false, self.layerNum + 1, confirmHandler, true, 10, nil, nil, nil, nil, nil, true)
				end)
			end,{anchorCcp=ccp(0.5,0.5)})

			return tabLayer
		end
	end
end

function acQcbsDialog:initTabLayer1_v1()
	local tabLayer = CCLayer:create()
	tabLayer:setPosition(0, 0)

	-- local contentLayer = CCNode:create()
	-- contentLayer:setContentSize(CCSizeMake(G_SW, 745))
	-- contentLayer:setAnchorPoint(ccp(0.5,1))
	-- contentLayer:setPosition(ccp(G_SW * 0.5, G_getH(tabLayer) - 392))
	-- tabLayer:addChild(contentLayer, 2)

	-- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	-- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

	G_addSp_noPlist(tabLayer,"public/acQcbs/ac_qcbs_bkg.jpg",ccp(320,G_SH-80),{anchorCcp=ccp(0.5,1)})
	-- local layerW, layerH = G_getW(contentLayer), G_getH(contentLayer)

	local vo = acQcbsVoApi:getVo()

	local bsPosCfg = {
		-- ccp(325.5, 821),  
		-- ccp(509.5, 747),
		-- ccp(571.5, 550),
		-- ccp(540.5, 356), 
		-- ccp(101.5, 356), 
		-- ccp(65.5, 550), 
		-- ccp(126.5, 748), 
		ccp(325.5, G_SH-315),  
		ccp(509.5, G_SH-389),
		ccp(571.5, G_SH-586),
		ccp(540.5, G_SH-780), 
		ccp(101.5, G_SH-780), 
		ccp(65.5, G_SH-586), 
		ccp(126.5, G_SH-388), 
	}
	local linePosCfg = {
		-- ccp(326.5, 767), 
		-- ccp(451.5, 695),
		-- ccp(493.5, 550), 
		-- ccp(465.5, 422), 
		-- ccp(161.5, 414),
		-- ccp(144.5, 549), 
		-- ccp(185.5, 694), 
		ccp(326.5, G_SH-369), 
		ccp(451.5, G_SH-441),
		ccp(493.5, G_SH-586), 
		ccp(465.5, G_SH-714), 
		ccp(161.5, G_SH-722),
		ccp(144.5, G_SH-586), 
		ccp(185.5, G_SH-442), 
	}

	self.fragComposeTv = G_createTableView(CCSizeMake(G_SW,G_SH), 1, function ()
        return CCSizeMake(G_SW, G_SH)
    end, function (cell, cellSize, idx, cellNum)
	
		local fragAvailableNum = 0
		for k = 1, 7 do
			local lightLine = G_addSp(cell,linePosCfg[k],"ac_qcbs_line"..k..".png",{anchorCcp=ccp(0.5,0.5)})
			G_addSp(cell,bsPosCfg[k],"ac_qcbs_bsc.png",{anchorCcp=ccp(0.5,0.5)})
			-- local item = getItemFromServer(string.format("active_qcbs_f%d", k), acQcbsVoApi:getComposeFragCost(string.format("f%d", k)))
			local item1 = {}
			item1.qcbs = {}
			item1.qcbs[1] = {}
			item1.qcbs[1]["f"..k] = acQcbsVoApi:getComposeFragCost("f"..k)
			item1.qcbs[1].index = 1
			local item = FormatItem(item1)[1]

			-- local fragIconSp = G_addSp(cell, bsPosCfg[k], string.format("ac_qcbs_prop_f%d.png", k), {anchorCcp = ccp(0.5,0.5), callFun = function ( ... )
				
			-- 	G_showNewPropInfo(self.layerNum + 1, true, true, nil, item, true)
			-- end, scale = 0.73,childNum=4})
			local fragIconSp = G_addItem(cell,self.layerNum,bsPosCfg[k],73,item,{anchorCcp=ccp(0.5,0.5),childNum=4,isNoBg=true})
			local grayFragIconSp = G_addSp(cell,bsPosCfg[k], string.format("ac_qcbs_bs1_%d.png", k), {anchorCcp = ccp(0.5,0.5), isgray = true, scale = 0.73, childNum=4})

			local num = acQcbsVoApi:getFragNum(item.key)
			if num < item.num then
				grayFragIconSp:setVisible(true)
				fragIconSp:setVisible(false)
			else
				fragAvailableNum = fragAvailableNum + 1
				grayFragIconSp:setVisible(false)
				fragIconSp:setVisible(true)
			end
			local numLb = G_addLb(cell,ccp(G_getPx(fragIconSp)-7, G_getPy(fragIconSp) - 45),num.."/1",20,{anchorCcp=ccp(0,0)})
			if num == 0 then
				numLb:setColor(G_ColorRed)
				lightLine:setVisible(false)
			end
		end

		local center = G_addSp(cell,ccp(318.5, G_SH-583),"ac_qcbs_yxbg.png",{anchorCcp=ccp(0.5,0.5),childNum=3})
		local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("ac_qcbs_yx.png"));
		loadingProgress:setType(kCCProgressTimerTypeRadial);
		loadingProgress:setPercentage(fragAvailableNum/7*100);
		loadingProgress:setAnchorPoint(ccp(0.5,0.5));
		loadingProgress:setPosition(318.5, G_SH-583)
		cell:addChild(loadingProgress,4)

		local bsStr = "ac_qcbs_bs1_0.png"
		if fragAvailableNum == 7 then
			bsStr = "ac_qcbs_bs0.png"
		end
		local bsCall = function()
			-- print("奖励预览")
			require("luascript/script/game/scene/gamedialog/activityAndNote/acQcbsHcjlDialog")
			local openDialog=acQcbsHcjlDialog
			local sd = openDialog:init(self.layerNum+1, CCSizeMake(540, 700),self)
			sceneGame:addChild(sd,self.layerNum+1)
		end
		-- G_addSp(cell,ccp(318.5, G_SH-583),bsStr,{anchorCcp=ccp(0.5,0.5),childNum=5,callFun=bsCall,touchNum=1})
		G_addBtn(cell,self.layerNum,ccp(318.5,G_SH-583),"",bsStr,bsStr,bsCall,{anchorCcp=ccp(0.5,0.5),childNum=5})
		local vo = acQcbsVoApi:getAcVo()
        local str = getlocal("ac_qcbs_hc")
        if vo.appear > 1 then
            str = getlocal("ac_qcbs_hc_v" .. vo.appear)
        end
		local composeBtn, composeMenu = G_addBtn(tabLayer,self.layerNum,ccp(G_SW/2,240),str,"newUI_btn1.png","newUI_btn1.png", function ( ... )
			
			local cb = function()
				acQcbsVoApi:sendRequest("synthes", {}, function (ret)
					if ret and ret.reward and next(ret.reward) then
						G_dadian2("acQcbs_synthes", #ret.reward)
					end

					-- self:playComposeAnim(contentLayer, function ( ... )
						local vo = acQcbsVoApi:getAcVo()
						if ret and ret.reward then --展示开启宝石后的奖励
								local content = {}
								for k, v in pairs(ret.reward) do
									local item = {}
									item.title = {str = getlocal("activity_qcbs_openbs",{k})}
									if vo.appear > 1 then
										item.title = {str = getlocal("activity_qcbs_openbs_v" ..vo.appear,{k})}
									end
									item.reward = FormatItem(v)
									FormatItem2(v,true,false)
									table.insert(content, item)
								end
								require("luascript/script/game/scene/gamedialog/activityAndNote/acQcbsRewardDialog")
								local openDialog=acQcbsRewardDialog
								local sd = openDialog:init(self.layerNum+1, CCSizeMake(640, math.min(200+#content*150,700)),self,content)
								sceneGame:addChild(sd,self.layerNum+1)

								if self["tabLayer3"] then
									self["tabLayer3"]:removeFromParentAndCleanup(true)
								end
								local tabLayer = self:initTabLayer3()
								self.bgLayer:addChild(tabLayer)
								-- tabLayer:setVisible(true)
								-- tabLayer:setPositionX(0)
								self["tabLayer3"] = tabLayer
								tabLayer:setVisible(false)
								tabLayer:setPositionX(9999)
								
								-- eventDispatcher:dispatchEvent("qcbs.refreshRank")
							
							-- G_requireLua("game/scene/gamedialog/rewardMultiShowSmallDialog")
							-- rewardMultiShowSmallDialog:showNewRewardDialog2(getlocal("ac_qcbs_name_bs"), content, self.layerNum + 1)
						end
						
					-- end)
				end)
			end
			for i=1,7,1 do
				G_addOneEff(cell,bsPosCfg[i],7,"ac_qcbs_xbsEff",{anchorCcp=ccp(0.5,0.5),isOne=true,isblend=true,blendInfo = {GL_SRC_ALPHA, GL_ONE}})
			end
			local cb1 = function()
				G_addOneEff(cell,ccp(318.5, G_SH-583),10,"ac_qcbs_dbsEff",{anchorCcp=ccp(0.5,0.5),isOne=true,callBack = cb,isblend=true,blendInfo = {GL_SRC_ALPHA, GL_ONE},childNum=6})
			end
			local del = CCDelayTime:create(0.5)
			local callFun = CCCallFunc:create(cb1)
			local seq = CCSequence:createWithTwoActions(del,callFun)
			center:runAction(seq)

		end,{anchorCcp=ccp(0.5,0.5),childNum=7})  

		if fragAvailableNum < 7 then
			composeBtn:setEnabled(false)
		end

		if base.serverTime > vo.et-86400 then
			composeBtn:setEnabled(false)
		end

		if G_isIPad(1,2) == 1 then
			composeMenu:setPosition(G_SW/2,150)
		end

    end)
    self.fragComposeTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.fragComposeTv:setPosition(ccp(0, 0))
    self.fragComposeTv:setMaxDisToBottomOrTop(0)
    tabLayer:addChild(self.fragComposeTv,4)

	

	-- local exchangeLb = G_addWrapLb(contentLayer, ccp(G_getPx(dealBtn), G_getPy(dealBtn) - G_getH(dealBtn) * 0.5 + 3), getlocal("activity_qcbs_trade"), G_getLS(50, 16), 140, {anchorCcp = ccp(0.5,1), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop})

-- 	--合成记录
-- 	local logBtn = G_addBtn(contentLayer,self.layerNum, ccp(78, 890),"","ac_qcbs_log.png","ac_qcbs_log.png",function ( ... )

-- 		acQcbsVoApi:sendRequest("getlog", {}, function (args)
-- 			local logList = {}
-- 			if args and args.logList then
-- 				logList = args.logList
-- 			end
-- 			if not logList or type(logList) ~= "table" or #logList == 0 then
-- 			   G_showTipsDialog(getlocal("activity_qcbs_noLog"))
-- 			   do return end
-- 		   end

-- 		   local record = {}
-- 		   for k, v in pairs(logList) do
-- 			   local reward = {}
-- 			   for m, n in pairs(v[2]) do
-- 				   local rList = FormatItem(n)
-- 				   for rk, rv in pairs(rList) do
-- 					   table.insert(reward, rv)
-- 				   end
-- 			   end
-- 			   local colorTb={nil, G_ColorYellowPro, nil}
-- 			   table.insert(record, {award = reward, time = v[3], desc = getlocal("activity_qcbs_logTitle", {v[1]}), colorTb = colorTb})
-- 		   end
-- 		   local function sortFunc(a,b)
-- 			   if a and b and a.time and b.time then
-- 				   return tonumber(a.time) > tonumber(b.time)
-- 			   end
-- 		   end
-- 		   table.sort(record, sortFunc)
-- 		   local function confirmHandler()
-- 		   end
-- 		   require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
-- 		   acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png", CCSizeMake(550, G_SH - 300), CCRect(130, 50, 1, 1), getlocal("activity_qcbs_composeLog"), record, false, self.layerNum + 1, confirmHandler, true, 10, nil, nil, nil, nil, nil, true)
-- 	   end)
	   
--    end,{anchorCcp=ccp(0.5,0.5)})

	return tabLayer
end

function acQcbsDialog:initTabLayer1_v2()
	local tabLayer = CCLayer:create()
	tabLayer:setPosition(0, 0)
	G_addSp_noPlist(tabLayer,"public/acQcbsV2/ac_qcbs_v2_bg.jpg",ccp(320,G_SH-609.5),{anchorCcp=ccp(0.5,0.5)})
	local vo = acQcbsVoApi:getVo()
  
	local MH = 1136
	local bsPosCfg = {
	  ccp(323, G_SH - ( MH - 824)), 
	  ccp(515, G_SH - ( MH - 744)),
	  ccp(574, G_SH - ( MH - 599)), 
	  ccp(543, G_SH - ( MH - 435)), 
	  ccp(120, G_SH - ( MH - 436)),
	  ccp(64, G_SH - ( MH - 599)), 
	  ccp(142, G_SH - ( MH - 744)), 
	}
	local linePosCfg = {
	  ccp(324, G_SH - ( MH - 770)), 
	  ccp(456, G_SH - ( MH - 695)),
	  ccp(506, G_SH - ( MH - 595)), 
	  ccp(475, G_SH - ( MH - 469)), 
	  ccp(178, G_SH - ( MH - 473)),
	  ccp(133, G_SH - ( MH - 599)), 
	  ccp(202, G_SH - ( MH - 700)), 
	}
	local offsetY = 10
	local txtPosCfg = {
	  ccp(322.527, G_SH - ( MH - 778.512) - offsetY), 
	  ccp(518.9, G_SH - ( MH - 699.697) - offsetY),
	  ccp(571.239, G_SH - ( MH - 554.863) - offsetY), 
	  ccp(542.824, G_SH - ( MH - 392.879) - offsetY), 
	  ccp(126.276, G_SH - ( MH - 391.865) - offsetY),
	  ccp(64.362, G_SH - ( MH - 555.967) - offsetY), 
	  ccp(135.182, G_SH - ( MH - 706.052) - offsetY), 
	}
  
	self.fragComposeTv = G_createTableView(CCSizeMake(G_SW,G_SH), 1, function ()
		  return CCSizeMake(G_SW, G_SH)
	  end, function (cell, cellSize, idx, cellNum)
	
	  local fragAvailableNum = 0
	  for k = 1, 7 do
		local lightLine = G_addSp(cell,linePosCfg[k],"ac_qcbs_v2_line"..k..".png",{anchorCcp=ccp(0.5,0.5)})
		G_addSp(cell,bsPosCfg[k],"ac_qcbs_v2_if.png",{anchorCcp=ccp(0.5,0.5)})
		local item1 = {}
		item1.qcbs = {}
		item1.qcbs[1] = {}
		local kk = k + 7
		item1.qcbs[1]["f"..kk] = acQcbsVoApi:getComposeFragCost("f"..kk)
		item1.qcbs[1].index = 1
		local item = FormatItem(item1)[1]
		local itemSp = G_addItem(cell,self.layerNum,bsPosCfg[k],100,item,{anchorCcp=ccp(0.5,0.5),childNum=4,isNoBg=true})
		itemSp:setOpacity(0)
		local grayFragIconSp = G_addSp(cell,bsPosCfg[k], string.format(item.pic, k), {anchorCcp = ccp(0.5,0.5), isGray = true, scale = 1, childNum=4})
		local fragIconSp = G_addSp(cell,bsPosCfg[k],"ac_qcbs_prop_f" ..kk .. "_big.png", {anchorCcp = ccp(0.5,0.5), scale = 1, childNum=4})
  
		local num = acQcbsVoApi:getFragNum(item.key)
		if num < item.num then
		  grayFragIconSp:setVisible(true)
		  fragIconSp:setVisible(false)
		else
		  fragAvailableNum = fragAvailableNum + 1
		  grayFragIconSp:setVisible(false)
		  fragIconSp:setVisible(true)
		end
		local numLb = G_addLb(cell,txtPosCfg[k],num.."/1",20,{anchorCcp=ccp(0.5,0.5),childNum=10})
		if num == 0 then
		  numLb:setColor(G_ColorRed)
		  lightLine:setVisible(false)
		end
	  end
  
	  local center = G_addSp(cell,ccp(318.5, G_SH-555),"ac_qcbs_v2_pro_bg.png",{anchorCcp=ccp(0.5,0.5),childNum=3})
	  local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("ac_qcbs_v2_pro.png"));
	  loadingProgress:setType(kCCProgressTimerTypeRadial);
	  loadingProgress:setPercentage(fragAvailableNum/7*100);
	  loadingProgress:setAnchorPoint(ccp(0.5,0.5));
	  loadingProgress:setPosition(318.5, G_SH-555)
	  cell:addChild(loadingProgress,4)
  
	  local bsStr = "ac_qcbs_v2_mid.png"
	  if fragAvailableNum == 7 then
		bsStr = "ac_qcbs_v2_mid.png"
	  end
	  local bsCall = function()
		-- print("奖励预览")
		require("luascript/script/game/scene/gamedialog/activityAndNote/acQcbsHcjlDialog")
		local openDialog=acQcbsHcjlDialog
		local sd = openDialog:init(self.layerNum+1, CCSizeMake(540, 700),self)
		sceneGame:addChild(sd,self.layerNum+1)
	  end
	  G_addBtn(cell,self.layerNum,ccp(324,G_SH-560),"",bsStr,bsStr,bsCall,{anchorCcp=ccp(0.5,0.5),childNum=5})
	  local vo = acQcbsVoApi:getAcVo()
        local str = getlocal("ac_qcbs_hc")
        if vo.appear > 1 then
            str = getlocal("ac_qcbs_hc_v" .. vo.appear)
        end
	  local composeBtn, composeMenu = G_addBtn(tabLayer,self.layerNum,ccp(G_SW/2,240),str,"newUI_btn5.png","newUI_btn5.png", function ( ... )
		
		local cb = function()
		  acQcbsVoApi:sendRequest("synthes", {}, function (ret)
			if ret and ret.reward and next(ret.reward) then
			  G_dadian2("acQcbs_synthes", #ret.reward)
			end
			  local vo = acQcbsVoApi:getAcVo()
			  if ret and ret.reward then --展示开启宝石后的奖励
				  local content = {}
				  for k, v in pairs(ret.reward) do
					local item = {}
					item.title = {str = getlocal("activity_qcbs_openbs",{k})}
					if vo.appear > 1 then
						item.title = {str = getlocal("activity_qcbs_openbs_v" ..vo.appear,{k})}
					end
					item.reward = FormatItem(v)
					FormatItem2(v,true,false)
					table.insert(content, item)
				  end
				  require("luascript/script/game/scene/gamedialog/activityAndNote/acQcbsRewardDialog")
				  local openDialog=acQcbsRewardDialog
				  local sd = openDialog:init(self.layerNum+1, CCSizeMake(640, math.min(200+#content*150,700)),self,content)
				  sceneGame:addChild(sd,self.layerNum+1)
			  end
		  end)
		end
		for i=1,7,1 do
		  G_addOneEff(cell,bsPosCfg[i],6,"ac_qcbs_v2_small",{startIdx = 0,anchorCcp=ccp(0.5,0.5),isOne=true,isblend=true,blendInfo = {GL_SRC_ALPHA, GL_ONE},childNum=20})
		end
		local cb1 = function()
		  G_addOneEff(cell,ccp(318.5, G_SH-555),9,"ac_qcbs_v2_big",{startIdx = 0,anchorCcp=ccp(0.5,0.5),isOne=true,callBack = cb,isblend=true,blendInfo = {GL_SRC_ALPHA, GL_ONE},childNum=20})
		end
		local del = CCDelayTime:create(0.5)
		local callFun = CCCallFunc:create(cb1)
		local seq = CCSequence:createWithTwoActions(del,callFun)
		center:runAction(seq)
  
	  end,{anchorCcp=ccp(0.5,0.5),childNum=7})  
  
	  if fragAvailableNum < 7 then
		composeBtn:setEnabled(false)
	  end
  
	  if base.serverTime > vo.et-86400 then
		composeBtn:setEnabled(false)
	  end
  
	  if G_isIPad(1,2) == 1 then
		composeMenu:setPosition(G_SW/2,150)
	  end
  
	  end)
	  self.fragComposeTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
	  self.fragComposeTv:setPosition(ccp(0, 0))
	  self.fragComposeTv:setMaxDisToBottomOrTop(0)
	  tabLayer:addChild(self.fragComposeTv,4)
	return tabLayer
end
function acQcbsDialog:initTabLayer2()
	local tabLayer = CCLayer:create()
	tabLayer:setPosition(0, 0)

	local vo = acQcbsVoApi:getVo()
	local bannerArr = {
		"public/acQcbs/ac_qcbs_banner.jpg", --version 1
		"public/acQcbsV2/ac_qcbs_v2_banner.jpg",
	}
	G_addSp_noPlist(tabLayer,bannerArr[self.vo.appear],ccp(G_SW*0.5,G_SH-82),{anchorCcp=ccp(0.5,1)})
	local str = getlocal("activity_qcbs_tab2_desc")
	local rateUpLbStr = getlocal("activity_qcbs_tab2_dropRateUp", {acQcbsVoApi:getCfg().upnum})
	if vo.appear > 1 then
		str = getlocal("activity_qcbs_tab2_desc_v" .. vo.appear)
		rateUpLbStr = getlocal("activity_qcbs_tab2_dropRateUp_v"  .. vo.appear, {acQcbsVoApi:getCfg().upnum})
	end
	local descLb = G_addWrapLb(tabLayer, ccp(40, G_SH - 480),str, G_getLS(20, 16), G_SW - 80, {anchorCcp = ccp(0,1), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop})

	local rateUpLb = G_addWrapLb(tabLayer, ccp(40, G_getPy(descLb) - G_getH(descLb) - 5),rateUpLbStr, G_getLS(20, 16), G_SW - 80, {anchorCcp = ccp(0,1), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop})

	local taskCfg = acQcbsVoApi:getCfg().task

	local sortFunc = function(task1,task2)
		return task1.key == vo.up
	end
	table.sort(taskCfg,sortFunc)

	local taskNum = SizeOfTable(taskCfg)

	local tvWidth, tvHeight = G_SW, G_SH - 405 - 30 - G_getH(descLb) - G_getH(rateUpLb) - 5 - 85
	local cellHeight = 140
	self.dropActionTv = G_createTableView(CCSizeMake(tvWidth, tvHeight), taskNum, function ()
        return CCSizeMake(tvWidth, cellHeight)
    end, function (cell, cellSize, idx, cellNum)
        
        local task = taskCfg[idx + 1]

        local args = {task.value}
        if task.key == "zy" then
        	args = {FormatNumber(task.value)}
        elseif task.key == "js1" then
        	args = {math.ceil(task.value / 60)}
		elseif task.key == "sc" then
			args = {task.value,getlocal("alienArms_shipColor"..task.quality)}
        end

        local cellBg = G_addSp(cell, ccp(tvWidth * 0.5, cellHeight), "bagItemBg2.png", {anchorCcp = ccp(0.5,1)})
		G_addSp(cellBg, ccp(G_getW(cellBg),0), "bagItemBg3.png", {anchorCcp=ccp(1,0),childNum=0})
		local taskName = getlocal("ac_xsnd_taskName_"..task.key, args)
        G_addWrapLb(cellBg, ccp(27, G_getH(cellBg) * 0.5), taskName, G_getLS(24, 18), 300, {anchorCcp = ccp(0,0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})


		local btnStr = getlocal("activity_heartOfIron_goto")
		if base.serverTime > vo.et-86400 then
			btnStr = getlocal("activity_heartOfIron_over")
		end

		local goBtn, goMenu = G_createBotton(cellBg, ccp(G_getW(cellBg) - 100, G_getH(cellBg) * 0.5), {btnStr, G_getLS(20, 18)}, "newUI_btn1.png", "newUI_btn1.png", "newUI_btn1.png", function (...)

			G_goToDialog(task.key, self.layerNum, true)

		end,1,-(self.layerNum - 1) * 20 - 2,1)
		if base.serverTime > vo.et-86400 then
			goBtn:setEnabled(false)
		end

		if vo.up == task.key then
			G_addSp(cellBg, ccp(G_getW(cellBg) - 240, G_getH(cellBg) * 0.5), "ac_qcbs_up.png", {anchorCcp = ccp(0.5,0.5)})
		end
    end)
    self.dropActionTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.dropActionTv:setPosition(ccp(0, 30))
    self.dropActionTv:setMaxDisToBottomOrTop(80)
    tabLayer:addChild(self.dropActionTv, 2)

	return tabLayer
end

function acQcbsDialog:initTabLayer3()
	local tabLayer = CCLayer:create()
	tabLayer:setPosition(0, 0)
	G_addSp_noPlist(tabLayer,"public/acQcbs/ac_qcbs_banner.jpg",ccp(G_SW*0.5,G_SH-82),{anchorCcp=ccp(0.5,1)})
	local acCfg = acQcbsVoApi:getCfg()
	local vo = acQcbsVoApi:getVo()

	socketHelper:sendReq("active.qcbs.ranklist",{},function (fn,data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			if sData.data.ranklist and #sData.data.ranklist>0 then
				local callback1 = function(cell,idx,cellH)
					local bgStr = "ac_bbw_rank_bkg4.png"
					if idx<3 then
						bgStr = "ac_bbw_rank_bkg"..(idx+1)..".png"
					end
					G_addSp(cell,ccp(G_SW/2,cellH/2),bgStr,{anchorCcp=ccp(0.5,0.5),childNum=1})

					if idx<3 then
						G_addSp(cell,ccp(50,cellH/2),"common_rank"..(idx+1).."Icon.png",{anchorCcp=ccp(0.5,0.5),childNum=2})
					else
						G_addLb(cell,ccp(50,cellH/2),""..(idx+1),20,{anchorCcp=ccp(0.5,0.5),childNum=2})
					end

					local head = playerVoApi:getPlayerPhotoSpGroup(sData.data.ranklist[idx+1][4],{sData.data.ranklist[idx+1][5],sData.data.ranklist[idx+1][6]},"Icon_BG.png",nil)
					head:setPosition(ccp(140,cellH/2))
					head:setAnchorPoint(ccp(0.5,0.5))
					head:setOpacity(255)
					cell:addChild(head,2)

					G_addLb(cell,ccp(220,cellH/2),sData.data.ranklist[idx+1][3],G_getLS(20,16),{anchorCcp=ccp(0,0.5),childNum=3})
					G_addLb(cell,ccp(500,cellH/2),sData.data.ranklist[idx+1][7],20,{anchorCcp=ccp(0,0.5),childNum=3})
				end
				local callback2 = function(isMoved)
					self.isMoved = isMoved
				end
				self.tv = G_addTv(tabLayer,ccp(0,180),self.layerNum,CCSizeMake(G_SW,G_SH-656),callback1,callback2,110,#sData.data.ranklist,{anchorCcp=ccp(0,0)})
			else
				G_addLb(tabLayer,ccp(G_SW/2,400),getlocal("ac_qcbs_zwsj"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
			end

			G_addSp(tabLayer,ccp(0,110),"ac_qcbs_rankInfoBg.png",{anchorCcp=ccp(0,0)})

			if sData.data.selfTimes < acQcbsVoApi:getCfg().rankScore then
				self.rankLb = G_addWrapLb(tabLayer,ccp(105,140),getlocal("ac_qcbs_wsb"),G_getLS(20,16),200,{anchorCcp=ccp(0.5,0.5)})
			else
				self.rankLb = G_addLb(tabLayer,ccp(50,140),getlocal("ac_qcbs_phjl1",{sData.data.selfrank}),20,{anchorCcp=ccp(0.5,0.5)})
			end

			G_addWrapLb(tabLayer,ccp(G_SW/2,140),playerVoApi:getPlayerName(),G_getLS(20,16),200,{anchorCcp=ccp(0.5,0.5)})
			self.selfTimes = G_addLb(tabLayer,ccp(500,140),""..sData.data.selfTimes,20,{anchorCcp=ccp(0.5,0.5)})

			G_addScale9Sp(tabLayer, ccp(0, 0), "ac_qcbs_bottomBkg.png", CCRect(110,52,1,1), CCSizeMake(G_SW, 100), {anchorCcp=ccp(0, 0),childNum=1})

			local rewardPreview = function()
				require("luascript/script/game/scene/gamedialog/activityAndNote/acQcbsPhjlDialog")
				local openDialog=acQcbsPhjlDialog
				local sd = openDialog:init(self.layerNum+1, CCSizeMake(650, 700))
				sceneGame:addChild(sd,self.layerNum+1)
			end
			G_addBtn(tabLayer,self.layerNum,ccp(80,50),"","ac_qcbs_reward.png","ac_qcbs_reward.png",rewardPreview,{anchorCcp=ccp(0.5,0.5),childNum=2})
			
			G_addWrapLb(tabLayer,ccp(G_SW/2,80),getlocal("ac_qcbs_sbtj",{acCfg.rankScore}),G_getLS(20,16),200,{anchorCcp=ccp(0.5,0.5),childNum=2,lbType="center"})

			local lqfunc = function()
				if sData.data.selfTimes < acQcbsVoApi:getCfg().rankScore or sData.data.selfrank > acCfg.rankList[#acCfg.rankList].rank[2] then
					G_showTipsDialog(getlocal("ac_qcbs_nwsb"))
					do return end
				end
				local cb = function(args)
					self.lqbtn:setEnabled(false)
				end
				acQcbsVoApi:sendRequest("rankreward",{rank=sData.data.selfrank},cb)
			end
			self.lqbtn = G_addBtn(tabLayer,self.layerNum,ccp(G_SW/2,40),getlocal("newGiftsReward"),"newUI_btn1.png","newUI_btn1.png",lqfunc,{anchorCcp=ccp(0.5,0.5),childNum=2})
			if base.serverTime > vo.et or base.serverTime < (vo.et-86400) or sData.data.qcbs.r1 ~= nil then
				self.lqbtn:setEnabled(false)
			end
		end
	end)

	return tabLayer
end

function acQcbsDialog:playComposeAnim(parent, callback)
    local composeAnimSp = G_addSp_noTouch(parent, ccp(G_getW(parent) * 0.5, G_getH(parent) - 28), "acQcbs_hcAnim1.png", {anchorCcp = ccp(0.5,1), scale = 2, childNum = 3, isOneOne = true})
    G_playFrame(composeAnimSp, {frmn = 15, perdelay = 0.1, frname = "acQcbs_hcAnim", callback = function ()
        composeAnimSp:removeFromParentAndCleanup(true)
        composeAnimSp = nil

        if callback then
        	callback()
        end
    end})
end

function acQcbsDialog:tick()
    if acQcbsVoApi:isEnd() then
        self:close()
        activityAndNoteDialog:closeAllDialog()
        do return end
    end
    self:refreshTimeLb()
    if self.dealBtn and tolua.cast(self.dealBtn, "CCSprite") then
    	--是否有未完成的交易返还碎片，或已完成的交易
	    local myTrade = acQcbsVoApi:getMyTrade()
	    if acQcbsVoApi:hasUnCompletedTradeCanGet() or acQcbsVoApi:isHasTraded(myTrade) then
	    	if not self.dealBtn.redPointSp then
	    		self.dealBtn.redPointSp = G_addSp(self.dealBtn, ccp(46, 50), "NumBg.png", {anchorCcp = ccp(0.5,0.5), scale = 0.5})
	    	end
	    else
	    	if self.dealBtn.redPointSp and tolua.cast(self.dealBtn.redPointSp, "CCSprite") then
	    		self.dealBtn.redPointSp:removeFromParentAndCleanup(true)
	    		self.dealBtn.redPointSp = nil
	    	end
	    end
    end
end

function acQcbsDialog:refreshTimeLb()
	if self.timeLb and tolua.cast(self.timeLb, "CCLabelTTF") then
		-- 排行榜领奖期显示最后一天
		self.timeLb:setString(acQcbsVoApi:getTimeStr(self.tabIdx == 3))
    end
end

function acQcbsDialog:dispose()
	spriteController:removePlist("public/acQcbs/acQcbs_imgsv1.plist")
    spriteController:removeTexture("public/acQcbs/acQcbs_imgsv1.png")
 	spriteController:removePlist("public/acQcbs/acQcbs_animv1.plist")
    spriteController:removeTexture("public/acQcbs/acQcbs_animv1.png")
	-- spriteController:removePlist("public/acQcbs/acQcbs.plist")
	-- spriteController:removeTexture("public/acQcbs/acQcbs.pvr.ccz")
	G_rp("public/acQcbs/acQcbs")
	G_rp("public/acQcbsV2/acQcbsV2")
	G_rp("public/acQcbsV2/acQcbsV2Effect")
	if self.vo and self.vo.appear == 2 then
		G_rj("public/acQcbsV2/ac_qcbs_v2_bg.jpg")
		G_rj("public/acQcbsV2/ac_qcbs_v2_banner.jpg")
	end
    eventDispatcher:removeEventListener("qcbs.jump", self.jumpListener)
    eventDispatcher:removeEventListener("overADay", self.overDayEventListener)
    eventDispatcher:removeEventListener("qcbs.refresh", self.refreshListener)
	eventDispatcher:removeEventListener("qcbs.refreshRank", self.refreshListener)
    self.jumpListener = nil
    self.overDayEventListener = nil
    self.refreshListener = nil
end

return acQcbsDialog
