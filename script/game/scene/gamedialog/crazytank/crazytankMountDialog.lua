--[[
	坐骑
]]

local crazytankMountDialog = class("crazytankMountDialog", smallDialog:new())


function crazytankMountDialog:dispose()
	self.heroMountLb = nil
	self.mountFreeTip = nil
	base:removeFromNeedRefresh(self)

    eventDispatcher:removeEventListener("overADay",self.listener)
    self.listener = nil

    eventDispatcher:removeEventListener("crazytank.mount.refresh", self.refreshListener)
    self.refreshListener = nil

    if G_isRjoygnml() or G_isCrazyna() then
    	G_rp("public/crazytank/crazytank_mount_head_other", 1)
	elseif G_isGermony() then
		G_rp("public/crazytank/crazytank_mount_head_de", 1)
    elseif G_isZhCNorZhTW() then
    	G_rp("public/crazytank/crazytank_mount_head", 1)
    else
    	G_rp("public/crazytank/crazytank_mount_head", 1)
    end

	G_rp("public/crazytank/crazytank_mount", 1)
	G_rp("public/crazytank/acCrazytankMountFirst_iconEffect", 1)

	crazytankVoApi:removeShowedDialog(self)

	self = nil
end


function crazytankMountDialog:ctor(layerNum)
	self.currentSelect = crazytankVoApi:getCurrentMountUse() --默认选中的是上阵中的将领

    crazytankVoApi:addShowedDialog(self)

    -- if G_isRjoygnml() or G_isCrazyna() then
    -- 	G_ap("public/crazytank/crazytank_mount_head_other", 1, true)
	-- elseif G_isGermony() then
	-- 	G_ap("public/crazytank/crazytank_mount_head_de", 1)
    -- elseif G_isZhCNorZhTW() then
    -- 	G_ap("public/crazytank/crazytank_mount_head", 1, true)
    -- else
    -- 	G_ap("public/crazytank/crazytank_mount_head", 1, true)
    -- end

    -- G_ap("public/crazytank/crazytank_mount", 1, true)
    -- G_ap("public/crazytank/acCrazytankMountFirst_iconEffect", 1)

	self.slotData = crazytankVoApi:getMountSlot() --槽位信息
	self.mountList = crazytankVoApi:getMountList() --坐骑信息

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum 

    local size = CCSizeMake(546, 870 )
    local titleStr = getlocal("crazytank_mount_title")

    local dialogBg, titleLb, closeBtn, closeMenu = G_CreateCrazytank_SmallDialog1(size, {titleStr }, handler(self, self.close), self.layerNum,{addBlackBg = true,touchNum=1} )
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(size.width,size.height)
    self:show()

	G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer)), "crazytank_mount_propbg.png", CCRect(10, 10, 1, 1),
     					CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0, layerNum = self.layerNum, touchNum = 3, anchorCcp = ccp(0.5, 0),callFun=handler(self, self.close)})

	G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, 0), "crazytank_mount_propbg.png", CCRect(10, 10, 1, 1),
     					CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0,layerNum = self.layerNum, touchNum = 3, anchorCcp = ccp(0.5, 1),callFun=handler(self, self.close)})

    --提示
    local strTb, formatTb = {}, {}
	for k = 1, 5 do
		local str = getlocal("crazytank_mount_i_" .. k)

        table.insert(strTb, str)
        local format = {}
        table.insert(formatTb, format)
    end

    --提示
    local function showRuleInfo( )
        require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, 
            getlocal("dialog_title_prompt"),
             strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})
    end

    local iPx =  G_getPx(titleLb) + G_getW(titleLb) + 50

    G_createBotton(titleLb:getParent(),ccp( iPx ,  G_getPy(titleLb) ),nil,"menuinfoicon.png","menuinfoicon.png","menuinfoicon.png",showRuleInfo, 
        1, -(self.layerNum - 1) * 20 - 10, 2, nil, ccp(0, 0.5))

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    -- self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,self.layerNum)

    --背景
	local bg = G_addSp_noPlist(self.bgLayer, "public/crazytank/crazytank_mount_bg.jpg", 
				ccp( G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer) - 57), {anchorCcp = ccp(0.5, 1)})

	--探索
	local searchTitleBg = G_addSp3(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, G_getPy(bg) - G_getH(bg) - 3 ) , 
								"crazytank_mount_downbg.png", {anchorCcp = ccp(0.5, 1)})
    G_addWrapLb2(searchTitleBg, ccp( G_getW(searchTitleBg) * 0.5, G_getH(searchTitleBg) * 0.5), getlocal("crazytank_mount_earnings"), 
        			G_getLS(19,19), G_getW(searchTitleBg) ,{ lbType = "center", anchorCcp = ccp(0.5, 0.5)})

	-- --收益的底
	-- local downSp = G_addScale9Sp2(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, G_getPy(searchTitleBg) - G_getH(searchTitleBg) -2) , "rankKuang.png", CCRect(15, 15, 2, 2),
    --  					CCSizeMake( G_getW(searchTitleBg), 150), { anchorCcp = ccp(0.5, 1)})


    --羁绊
	local icon = G_addSp3(bg, ccp( 10, 20), "crazy_mount_fetter_icon.png", { anchorCcp = ccp(0, 0.5)})
	local fetterLb = G_addLb(bg, ccp(G_getPx(icon) + G_getW(icon) + 5  , 20 ), getlocal("crazytank_fetter_tip"),
							G_getLS(19, 19), { fColor = nil,  anchorCcp = ccp(0, 0.5)})

	local onClickFetter = function()
		if not crazytankVoApi:isFetterOpen() then
	            local tipStr = getlocal("crazytank_fetter_noopen")
	            --飘字
	            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),tipStr, 28)
			return
		end
	    local crazytankFetterDialog = require "luascript/script/game/scene/gamedialog/crazytank/mount/crazytankFetterDialog"
	    crazytankFetterDialog:create(self.layerNum + 1)
	end
	G_addScale9Sp2(bg, ccp(G_getPx(icon), G_getPy(fetterLb)), "crazytank_mount_propbg.png", CCRect(10, 10, 1, 1),
     					CCSizeMake( G_getW(icon) + G_getW(fetterLb) * 1.2, G_getH(fetterLb) * 2), { opacity = 0, touchNum = 10, layerNum = self.layerNum,  anchorCcp = ccp(0, 0.5), callFun = onClickFetter,clickWait=true, })	
	

	--获取将领
	local getLb = G_addLb(bg, ccp(G_getW(bg) - 10, 20 ), getlocal("crazytank_mount_get"),
							G_getLS(19, 19), { fColor = G_ColorYellow,  anchorCcp = ccp(1, 0.5)})
	self.heroMountLb = getLb
	local icon = G_addSp3(bg, ccp( G_getPx(getLb) - G_getW(getLb) - 5, 20), "crazytank_mount_get_icon.png", { anchorCcp = ccp(1, 0.5)})
	local onClickGet = function()
        crazytankVoApi:openGetMountDialog(self.layerNum + 1)
	end

	local recruitBtn = G_addScale9Sp2(bg, ccp(G_getPx(getLb) - G_getW(getLb) * 0.5, G_getPy(getLb)), "crazytank_mount_propbg.png", CCRect(10, 10, 1, 1),
     					CCSizeMake(G_getW(getLb) * 1.7, G_getH(getLb) * 2), { opacity = 0, touchNum = 10, layerNum = self.layerNum,  anchorCcp = ccp(0.5, 0.5), callFun = onClickGet,clickWait=true, })	
	
	do --获取将领加个动画
		local iconAniSp = G_addSp3(icon, getCenterPoint(icon), "crazytank_mount_get_ani1.png", { anchorCcp = ccp(0.5, 0.5)})
		local spcArr = CCArray:create()
        for kk = 1, 10 do
            local nameStr = "crazytank_mount_get_ani"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            spcArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(spcArr)
        animation:setDelayPerUnit(0.1)
        iconAniSp:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
	end


	--探索将领
	local expNum, expMax = crazytankVoApi:getMountExploreNum()
	local expStr = getlocal("crazytank_mount_search", { expNum, expMax})
	self.expLb = G_addLb(bg, ccp(G_getW(bg) * 0.5, 260 ), expStr,
							G_getLS(20, 20), {  anchorCcp = ccp(0.5, 0.5)})

	self.rowNum = 5  --一行5个
   	local cellNum = math.ceil(SizeOfTable(self.mountList) / self.rowNum ) 
    local height = 200
    local tvSize = CCSizeMake(G_getW(bg), height)
    local cellSize = CCSizeMake( tvSize.width,  110)
    --普通
	self.tv = G_createTableView(tvSize, cellNum, cellSize, handler(self, self.tableCellAtIndex) )
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 40)
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 2)
    bg:addChild(self.tv)

    --上下两个屏蔽
	G_addScale9Sp2(bg, ccp( G_getW(bg) * 0.5, 240), "crazytank_mount_propbg.png", CCRect(10, 10, 1, 1),
     					CCSizeMake(G_getW(bg), 440), { opacity = 0, layerNum = self.layerNum, touchNum = 3, anchorCcp = ccp(0.5, 0)})

	G_addScale9Sp2(bg, ccp( G_getW(bg) * 0.5, 40), "crazytank_mount_propbg.png", CCRect(10, 10, 1, 1),
     					CCSizeMake(G_getW(bg), 230), { opacity = 0,layerNum = self.layerNum, touchNum = 3, anchorCcp = ccp(0.5, 1)})

	self:refreshRecruitProp()
	self:refreshMountHead()
	self:refreshEarnings()


    self.refreshListener = function (event, data)
    	if data then
    		if data.action == "prop" then
    			self:refreshRecruitProp()
    		elseif data.action == "mount" then
    			self:refreshMountTv()
    		elseif data.action == "activity" then
    			self:refreshAcBtn()
    		end
    	end
    	
    end
    eventDispatcher:addEventListener("crazytank.mount.refresh", self.refreshListener)

    local function listener(event,data)
        crazytankVoApi:sockRequest("get", {rf = true}, function ()
            self:refreshMountTv()
        end)
    end
    self.listener = listener
    if(eventDispatcher:hasEventHandler("overADay",self.listener)==false)then
        eventDispatcher:addEventListener("overADay",self.listener)
    end 

    base:addNeedRefresh(self)

    self:refreshAcBtn()

	-- if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 209 then
	-- 	if self.guideStudyBtn then
	-- 		crazyTankGuideMgr:setGuideStepField(210, nil)
	-- 		crazyTankGuideMgr:setGuideStepField(211, self.guideStudyBtn)
	-- 		crazyTankGuideMgr:setGuideStepField(214, recruitBtn)
	-- 		crazyTankGuideMgr:toNextStep()
	-- 	else
	-- 		crazyTankGuideMgr:endNewGuid()
	-- 	end
	-- end
	crazytankVoApi:checkFetterOpen()
end

--活动图标
function crazytankMountDialog:refreshAcBtn()
	if not self.acNode then --活动图标
		self.acNode = CCNode:create()
		self.acNode:setPosition(G_getW(self.bgLayer) - 60 , G_getH(self.bgLayer) - 100)
		self.bgLayer:addChild(self.acNode, 1)
	end
	self.acNode:removeAllChildrenWithCleanup(true)

    local _, mountFirstAllBuy = crazytankVoApi:getMountFirstGiftData()
    if not mountFirstAllBuy then
	    --首充活动
	    local function onClickFirst( )
	    	crazytankVoApi:openMountFirstDialog(self.layerNum + 1)
	    end

	    local acbtnpic = "crazytank_mount_first_icon.png"
	    if G_isRjoygnml() or G_isCrazyna() then
	        acbtnpic = "crazytank_mount_first_icon_other.png"
	    elseif G_isZhCNorZhTW() then
	        acbtnpic = "crazytank_mount_first_icon.png"
	    elseif G_isGermony() then
	        acbtnpic = "crazytank_mount_first_icon_de.png"
	    end
	    local acbtn = G_createBotton(self.acNode,ccp(0, 0 ),nil,acbtnpic,acbtnpic,acbtnpic,onClickFirst, 
	        				1, -(self.layerNum - 1) * 20 - 10, 2, nil, ccp(0.5, 0.5))

		local acnameBg = G_addSp3(acbtn, ccp(G_getW(acbtn) * 0.5, 5 ), "crazytank_mount_first_iconname_bg.png", { zorder = 1, anchorCcp = ccp(0.5, 0)})
		G_addLb(acnameBg, ccp(G_getW(acnameBg) * 0.5, G_getH(acnameBg) * 0.5 ), getlocal("crazytank_mount_firstgift_name"),
								G_getLS(18, 16), {  anchorCcp = ccp(0.5, 0.5)})
		do --礼包上特效
			local anctionSp = G_addSp3(acbtn, getCenterPoint(acbtn), "acCrazytankMountFirst_iconEffect1.png", { anchorCcp = ccp(0.5, 0.5)})
		    local sArr = CCArray:create()
		    for kk = 1, 10 do
		        local nameStr = "acCrazytankMountFirst_iconEffect"..kk..".png"
		        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
		        sArr:addObject(frame)
		    end
		    local animation = CCAnimation:createWithSpriteFrames(sArr)
		    animation:setDelayPerUnit(0.1)
		    anctionSp:runAction( CCRepeatForever:create(CCAnimate:create(animation)	) ) 
		end
    end
end


--点击解锁槽位
function crazytankMountDialog:onClickAddMountLimit()
	if self.tv and self.tv:getIsScrolled() then return end

    if self.slotData.unlocknum < self.slotData.maxpos then --去买

		local b1 = crazytankVoApi:getB1()
		if b1 < self.slotData.cost.b1 then
	        local tipStr = getlocal("activity_yrj_clownNotEnough", {getlocal("commonPropName_crazytank_p1")} )
	        --飘字
	        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
	                tipStr, 28)
		else
			local function onConfirm()
				crazytankVoApi:sockRequest("mount.buylock", {}, function ()
				    local tipStr = getlocal("vip_tequanlibao_goumai_success")
				    --飘字
				    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
				            tipStr, 28)

				    -- playerVoApi:setB1(crazytankVoApi:getB1() - self.slotData.cost.b1 )
					eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

					self:refreshMountTv()
				end)
			end

	    	local buyTipStr = getlocal("crazytank_mount_slotbuy", { self.slotData.cost.b1})
	    	-- G_dailyConfirm("mount.slot.buy", buyTipStr, onConfirm, self.layerNum+1)

            smallDialog:showSureAndCancle("graybg", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), 
                    CCRect(168, 86, 10, 10), onConfirm, getlocal("dialog_title_prompt"), buyTipStr, nil, self.layerNum + 1)

		end
    else --不可以买
        local tipStr = getlocal("crazytank_mount_slotmax")
        --飘字
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                tipStr, 28)
    end
end

--收益
function crazytankMountDialog:refreshEarnings()
	if not self.earningsNode then
		self.earningsNode = CCNode:create()
		self.bgLayer:addChild(self.earningsNode, 1)
		self.earningsNode:setPosition(0, -5)
	end
	self:removeMnyBtnRedTip()
	self.earningsNode:removeAllChildrenWithCleanup(true)

	local yield = crazytankVoApi:getExpYield(self.currentSelect)

	local px, fontSize = G_getLS(50, 20), G_getLS(22, 16)

	--预计收益
	local lb1 = G_addLb(self.earningsNode, ccp( px, 135), getlocal("crazytank_mount_predict"),
					fontSize, { fColor = nil, anchorCcp = ccp(0, 0.5)})
	--图标
	local icon1 = G_addSp3(self.earningsNode, ccp(G_getPx(lb1) + G_getW(lb1), G_getPy(lb1)), "crazytank_p11.png", { scale = 0.4, anchorCcp = ccp(0, 0.5)})
	--数量
	local predictNum = yield.totalYield .. "/h"
	G_addLb(self.earningsNode, ccp( G_getPx(icon1) + G_getW(icon1, true) + 5 , G_getPy(lb1)), predictNum,
				fontSize, { fColor = nil, anchorCcp = ccp(0, 0.5)})
	--当前将领
	local lb2 = G_addLb(self.earningsNode, ccp( px, 95), getlocal("crazytank_mount_current"),
					fontSize, { fColor = nil, anchorCcp = ccp(0, 0.5)})
	--图标
	local icon2 = G_addSp3(self.earningsNode, ccp(G_getPx(lb2) + G_getW(lb2), G_getPy(lb2)), "crazytank_p11.png", { scale = 0.4, anchorCcp = ccp(0, 0.5)})
	--数量
	local currentNum = yield.curYield .. "/h"
	G_addLb(self.earningsNode, ccp( G_getPx(icon2) + G_getW(icon2, true) + 5 , G_getPy(lb2)), currentNum,
				fontSize, { fColor = nil, anchorCcp = ccp(0, 0.5)})
	
	--总
	local lb3 = G_addWrapLb2(self.earningsNode, ccp(px, 55), getlocal("crazytank_mount_have"),  fontSize, 170 ,{ zorder = 1, anchorCcp = ccp(0, 0.5) })
	

	--进度条
    local proStr = yield.totalGetYield .. "/" .. yield.getMax 
    local proTag = 1001
    local bgTag = 100001
    AddProgramTimer(self.earningsNode, ccp( G_getW(self.bgLayer) * 0.5 + 30 , G_getPy(lb3) ),
    					proTag, 25, proStr, "crazytank_mount_progressbg.png", "crazytank_mount_progress.png", bgTag, 1, 1, nil, nil, 20)
    local prog = self.earningsNode:getChildByTag(proTag)
    prog = tolua.cast(prog, "CCProgressTimer")
    local percent = math.floor( yield.totalGetYield / yield.getMax  * 100 )
    if percent > 100 then percent = 100 end
    prog:setPercentage(percent)

    --领取按钮
    local btnInfo = {}
          btnInfo[1] = getlocal("daily_scene_get")
          btnInfo[2] = G_getLS(18, 16)
          btnInfo[3] = G_ColorBlack

	local btn = G_createBotton(self.earningsNode, ccp(400 + 50, G_getPy(lb3) ), btnInfo, "crazytank_mount_get.png", "crazytank_mount_get_down.png", "crazytank_mount_get.png", function (...)
			
		local oldNum = crazytankVoApi:getPropNum("p11")
		--去领收益
        crazytankVoApi:sockRequest("mount.draw", {}, function ()
        	local newNum = crazytankVoApi:getPropNum("p11")
        	local getNum = newNum - oldNum
			local reward ={ct={{p11=getNum,index=1}}}
			FormatItem2(reward,nil,true) --飘奖励

			self:refreshRecruitProp()
            self:refreshMountTv()
        end)
	end, 1, -(self.layerNum - 1) * 20 - 10, 0, nil, ccp(0, 0.5))

	self.mnyBtn = btn
	if yield.totalGetYield > 0 then
		btn:setEnabled(true)
	else
		btn:setEnabled(false)
	end
end

function crazytankMountDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
	local isize = 78
    local itemSpace = 20
    local firstPosX = G_getCenterSx(cSize.width, isize, self.rowNum, itemSpace)	

    for index = 1, self.rowNum do
    	local realIndex = idx * self.rowNum + index
    	local px = firstPosX + (2 * index - 1) * isize / 2 + (index - 1) * itemSpace - isize / 2
    	local headPos = ccp(px, cSize.height - 5)
    	local info = self.mountList[realIndex]
    	if info.unlock then

    		local headBg = G_addScale9Sp2(cell,  headPos, "crazytank_mount_cellbg.png", CCRect(30, 30, 1, 1),
								CCSizeMake( isize , isize), {anchorCcp = ccp(0.5, 1)})
			
    		if info.id then
    			local pic = "crazytank_hq" .. info.ra .. ".png"
    			G_addSp3(headBg, getCenterPoint(headBg) , pic, {anchorCcp = ccp(0.5, 0.5)})
		
    			local onClickHead = function()
			        if G_checkClickEnable() == false then
			            do return end
			        else
			            base.setWaitTime = G_getCurDeviceMillTime()
			        end
			        --PlayEffect(audioCfg.mouseClick)
			        if self.tv and self.tv:getIsScrolled() then return end
			        if realIndex == self.currentSelect then return end --两次点一样的

			        self.currentSelect = realIndex
			        self:refreshMountTv()
    			end

    			local headPic = "crazytank_mount_icon" .. info.id .. ".png"
    			local headSp = G_addSp3(headBg,  getCenterPoint(headBg), headPic, { callFun = onClickHead, touchNum = 1, layerNum = self.layerNum, anchorCcp = ccp(0.5, 0.5)})

				if info.use then
				    --一个标志
					G_addSp3(headBg, ccp(62, 62), "LegionCheckBtnUn.png", { scale = 0.5, anchorCcp = ccp(0.5, 0.5)})
					G_addSp3(headBg, ccp(62, 62), "LegionCheckBtn.png", { scale = 0.5, anchorCcp = ccp(0.5, 0.5)})
				end

				if info.exploreStatus == 2 then --月卡标准
					G_addSp3(headBg, ccp(10, 70), "crazytank_mount_card_flag.png", { scale = 1, anchorCcp = ccp(0.5, 0.5)})
				end
    			--等级
    			G_addLb(headBg, ccp(G_getW(headBg) * 0.5,1), getlocal("fightLevel", {info.lv}), G_getLS(19, 19), {  anchorCcp = ccp(0.5, 0)})
	    		
				if self.currentSelect == realIndex then
					--选中框
					G_addScale9Sp2(cell,  ccp(px, G_getPy(headBg) - G_getH(headBg) * 0.5), "crazytank_tankselectbg.png", CCRect(29, 29, 1, 1),
								CCSizeMake( G_getW(headBg, true) + 5 , G_getH(headBg, true) + 5), {anchorCcp = ccp(0.5, 0.5)})
				end


				if info.exploreStatus == 1 or info.exploreStatus == 2 then --取消探索
					local searchBtn = G_createBotton(cell, ccp(px, G_getPy(headBg) - G_getH(headBg) - 5 ), {}, "crazytank_mount_search.png", "crazytank_mount_search_down.png", "crazytank_mount_search.png", function (...)
						if self.tv and self.tv:getIsScrolled() then return end

				        crazytankVoApi:sockRequest("mount.explore", {id = realIndex, cm = true}, function ()

				            self:refreshMountTv()
				        end)
					end, 1, -(self.layerNum - 1) * 20 - 1, 0, nil, ccp(0.5, 1))
					G_addLb(searchBtn, getCenterPoint(searchBtn), getlocal("crazytank_mount_no_exp"), G_getLS(16, 14), {anchorCcp = ccp(0.5, 0.5)})
				elseif info.exploreStatus == 0 then --可以探索
					local btn = G_createBotton(cell, ccp(px, G_getPy(headBg) - G_getH(headBg) - 5 ), btnInfo, "crazytank_mount_search.png", "crazytank_mount_search_down.png", "crazytank_mount_search.png", function (...)
						if self.tv and self.tv:getIsScrolled() then return end

						--寻找下空位置
				        crazytankVoApi:sockRequest("mount.explore", {id = realIndex}, function ()

				            self:refreshMountTv()

				            --  if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 211 then
				            --  	crazyTankGuideMgr:toNextStep()
				            --  end
				        end)

					end, 1, -(self.layerNum - 1) * 20 - 1, 0, nil, ccp(0.5, 1))
					G_addLb(btn, getCenterPoint(btn), getlocal("startResearch"), G_getLS(16, 14), {anchorCcp = ccp(0.5, 0.5)})

					if realIndex == 1 then
						self.guideStudyBtn = btn
					end
				end
    		end
    	else
    		local headBg = G_addScale9Sp2(cell,  headPos, "crazytank_mount_cellbg.png", CCRect(30, 30, 1, 1),
								CCSizeMake( isize , isize), {callFun = handler(self, self.onClickAddMountLimit), layerNum = self.layerNum, touchNum = 1, anchorCcp = ccp(0.5, 1)})
    		G_addSp3(headBg,  getCenterPoint(headBg), "crazytank_mount_lock.png", { anchorCcp = ccp(0.5, 0.5)})
    	end
    end

end

--刷新列表
function crazytankMountDialog:refreshMountTv()
	self.slotData = crazytankVoApi:getMountSlot()
	self.mountList = crazytankVoApi:getMountList() 
	local maxSlot = crazytankVoApi:getMountGetMax()
	if self.currentSelect > maxSlot then
		self.currentSelect = maxSlot
	end

	local limitStr = self.slotData.unlocknum .. "/" .. self.slotData.maxpos
	-- if self.limitLb then
	-- 	self.limitLb:setString(limitStr)
	-- end

	self.guideStudyBtn = nil
	if self.tv then
	    local recordPoint = self.tv:getRecordPoint()
	    self.tv:reloadData()
	    self.tv:recoverToRecordPoint(recordPoint)
	end

	self:refreshMountHead()

	if self.expLb then
		local expNum, expMax = crazytankVoApi:getMountExploreNum()
		local expStr = getlocal("crazytank_mount_search", { expNum, expMax})
		self.expLb:setString(expStr)
	end

	self:refreshEarnings()
end


--坐骑头像
function crazytankMountDialog:refreshMountHead()
	if not self.headNode then
		self.headNode = CCNode:create()
		self.bgLayer:addChild(self.headNode, 1)
		self.headNode:setPosition(128, G_getH(self.bgLayer) - 215)
	end
	self.headNode:removeAllChildrenWithCleanup(true)

	local current = self.mountList[self.currentSelect]
	G_addSp3(self.headNode, ccp(0, 0), "crazytank_mount_head_bg.png", { anchorCcp = ccp(0.5, 0.5)})

	-- dump(current, "current ===> ", 10)
	if current then
		--品质
		local qualityPic = "crazytank_mount_r" .. current.ra .. ".png"
		G_addSp3(self.headNode, ccp(0, 0), qualityPic, { anchorCcp = ccp(0.5, 0.5)})

		--头像
		G_addSp3(self.headNode, ccp(0, 0), current.pic, { anchorCcp = ccp(0.5, 0.5)})

		if not current.use then --没上阵
			--上阵
			local btnInfo = {}
			 	  btnInfo[1] = getlocal("alliance_war_battle_btn")
			 	  btnInfo[2] = G_getLS(25, 18)
		    G_createBotton(self.headNode, ccp(0, -120), btnInfo, "crazytank_mount_use.png", "crazytank_mount_use.png", "crazytank_mount_use.png", function (...)
		        crazytankVoApi:sockRequest("mount.use", {id = self.currentSelect}, function ()
		            local tipStr = getlocal("crazytank_mount_use_succ")
		            --飘字
		            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
		                    tipStr, 28)

		            self:refreshMountTv()
		            eventDispatcher:dispatchEvent("crazytank.dialog.refresh",  {action = "otherfunc.refresh"})
		        end)
		    end, 1, -(self.layerNum - 1) * 20 - 10, 0, nil, ccp(0.5, 0.5))
		else
			--上阵中
			local btnInfo = {}
			 	  btnInfo[1] = getlocal("crazytank_mount_using")
			 	  btnInfo[2] = G_getLS(25, 18)
  			 	  btnInfo[3] = ccc3(240, 240, 240) 
		    G_createBotton(self.headNode, ccp(0, -120), btnInfo, "crazytank_use_bg.png", "crazytank_use_bg.png", "crazytank_use_bg.png", function (...)

		    end, 1, -(self.layerNum - 1) * 20 - 10, 0, nil, ccp(0.5, 0.5))	
		end

		if ( not current.use) and (current.exploreStatus ~= 1) and (current.exploreStatus ~= 2) then --放生 正在骑的和探索的不能放生
		    
		    G_createBotton(self.headNode, ccp(52, -70), nil, "crazytank_mount_layoff.png", "crazytank_mount_layoff.png", "crazytank_mount_layoff.png", function (...)
		        
		        local backTb = crazytankVoApi:getMountFreeBack(current.id, current.lv)
		        local sureFunc = function()
			        crazytankVoApi:sockRequest("mount.free", {id = self.currentSelect}, function ()
			            local tipStr = getlocal("crazytank_mount_free_succ")
			            --飘字
			            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
			                    tipStr, 28)

			            --把道具加回来
			            crazytankVoApi:addProp(backTb.key, backTb.num)

			            self:refreshMountTv()
			            self:refreshRecruitProp()

						eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "attributes"})
			        end)
		        end

				backTb.id = current.id
				backTb.lv = current.lv

				crazytankVoApi:openMountFreeAskDialog(self.layerNum + 1,backTb, sureFunc )

		    end, 1, -(self.layerNum - 1) * 20 - 10, 0, nil, ccp(0.5, 0.5))
		end
	end


	if not self.buffNode then
		self.buffNode = CCNode:create()
		self.bgLayer:addChild(self.buffNode, 1)
		self.buffNode:setPosition( G_getPx(self.headNode) + 90 , G_getPy(self.headNode) + G_getLS(90, 95))
	end
	self.buffNode:removeAllChildrenWithCleanup(true)

	--名称
	local nameBg =G_addSp3(self.buffNode, ccp(0, 0), "crazytank_mount_namebg2.png", { anchorCcp = ccp(0, 1)})
	
	if current then
		local nameLb = G_addWrapLb2(nameBg, ccp(25, G_getH(nameBg) * 0.5 + 3.5 ), current.name,  G_getLS(30, 25), 200 ,{anchorCcp = ccp(0, 0.5) })
		nameLb:setColor(crazytankVoApi.ecolor[current.ra])
	end

	local attPy = G_getPy(nameBg) - G_getH(nameBg) - G_getLS(10, 3)
	local scorePx = nil
	local realAttIndex = 1
	local attH = G_getLS(30, 45)
	--三行属性
	for row = 1, 3 do
		local attBg = G_addScale9Sp2(self.buffNode, ccp(0, attPy), "crazytank_mount_attbg.png", CCRect(10, 10, 1, 1),
							CCSizeMake(270, attH), {anchorCcp = ccp(0, 1)})
		attPy = attPy - G_getH(attBg) - 3
		scorePx = G_getPx(attBg) + G_getW(attBg)

		if current then
			local createAttDes = function(info, pos)
				local attStr = getlocal("crazytank_property_" .. info.key, {  ( info.value * 100 )}) .. "%" 
				G_addWrapLb2(attBg, pos, attStr, G_getLS(20, 16), G_getW(attBg) * 0.5 ,{fColor= G_ColorBlack })
			end

			local att = current.att
			--第一列
			local colItem1 = att[row]
			if colItem1 then
				createAttDes(colItem1, ccp(5, G_getH(attBg) * 0.5 ) )
			end

			--第二列
			local colItem2 = att[row + 3]
			if colItem2 then
				createAttDes(colItem2, ccp(G_getW(attBg) * 0.5, G_getH(attBg) * 0.5) )
			end
		end
	end

	--评分
	local scoreBg =G_addSp3(self.buffNode, ccp(scorePx, G_getLS(0, 15)), "crazytank_mount_scorebg.png", { anchorCcp = ccp(1, 1)})
	G_addLb(scoreBg, ccp(G_getW(scoreBg) * 0.5, G_getH(scoreBg) - 12 ), getlocal("crazytank_mount_score"),
					G_getLS(19, 19), { fColor = ccc3(167,165,164), anchorCcp = ccp(0.5, 0.5)})
	--分数
	local scoreNum = "66"
	G_addLb(scoreBg, ccp(G_getW(scoreBg) * 0.5, 13 ), scoreNum, G_getLS(21, 21), {anchorCcp = ccp(0.5, 0.5)})
	scoreBg:setVisible(false)

	local statePy = attPy - G_getLS(55, 45)
	local statePx = 0
	--养成阶段
	for state = 1, 5 do
		local stateBg =G_addSp3(self.buffNode, ccp(statePx, statePy), "crazytank_mount_statebg.png", { anchorCcp = ccp(0, 0.5)})
		statePx = statePx + G_getW(stateBg) + 2

		if current then
			if state <= current.lvup.cellNum then
				G_addSp3(stateBg, ccp(G_getW(stateBg) * 0.5, G_getH(stateBg) * 0.5), "crazytank_mount_state.png", { anchorCcp = ccp(0.5, 0.5)})
			end
		end
	end
	
	if current then
		local stateStr = getlocal("crazytank_mount_state", { current.lvup.adv })
		G_addWrapLb2(self.buffNode, ccp(0, statePy + 25 ), stateStr, 
	            		G_getLS(21, 18), 155 ,{fColor= G_ColorBlack })

		local propNum = current.lvup.costnum[current.lv + 1] 
		--升级按钮
	    local lvUpBtn = G_createBotton(self.buffNode, ccp(scorePx, statePy + 10), nil, "crazytank_mount_up_down.png", "crazytank_mount_up_down.png", "crazytank_mount_up_down.png", function (...)
		    	local haveNum = crazytankVoApi:getPropNum(current.lvup.cost)    
		    	if haveNum < propNum then
			        local tipStr = getlocal("activity_yrj_clownNotEnough", {getlocal("crazytank_name_" .. current.lvup.cost )} )
			        --飘字
			        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
			                tipStr, 28)
			        return
		    	end

		        crazytankVoApi:sockRequest("mount.upgrade", {id = self.currentSelect}, function ()

					if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 212 then
						crazyTankGuideMgr:toNextStep()
					end	
	
		        	crazytankVoApi:consumeProp(current.lvup.cost, propNum)
			        local tipStr = getlocal("alien_tech_upgrade_success")
			        --飘字
			        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
			                tipStr, 28)

		            self:refreshMountTv()
		            self:refreshRecruitProp()
		            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
		            eventDispatcher:dispatchEvent("crazytank.dialog.refresh",  {action = "otherfunc.refresh"})
					eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "attributes"})
		        	crazytankVoApi:checkFetterOpen()
		        end)
	    end, 1, -(self.layerNum - 1) * 20 - 10, 0, nil, ccp(1, 0.5))	

	    if current.lvup.maxlv == current.lv then --已满级
	    	lvUpBtn:setEnabled(false)
	    	G_addLb(lvUpBtn, ccp(G_getW(lvUpBtn)* 0.5, G_getH(lvUpBtn) * 0.5), 
	    			getlocal("alliance_lvmax"), 25, {anchorCcp = ccp(0.5, 0.5)})
	    else
			local icon = G_addSp3(lvUpBtn, ccp(G_getW(lvUpBtn) * 0.5 - 2, G_getH(lvUpBtn) - 13 ), "crazytank_" .. current.lvup.cost .. ".png", { scale = 0.3, anchorCcp = ccp(1, 0.5)})
			--数量
		    G_addLb(lvUpBtn, ccp(G_getPx(icon) + 5, G_getPy(icon)), propNum, 18, { fColor = G_ColorBlack, anchorCcp = ccp(0, 0.5)})
		    G_addLb(lvUpBtn, ccp(G_getW(lvUpBtn)* 0.5, 14), getlocal("upgradeBuild"), 20, {anchorCcp = ccp(0.5, 0.5)})
	    end

		if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 211 then
			crazyTankGuideMgr:setGuideStepField(212, lvUpBtn)
			crazyTankGuideMgr:setGuideStepField(213, nil)
			crazyTankGuideMgr:toNextStep()
		end
	end

end

--招募道具 p10 培养道具 p11
function crazytankMountDialog:refreshRecruitProp()
	if not self.recruitNode then
		self.recruitNode = CCNode:create()
		self.bgLayer:addChild(self.recruitNode, 1)
		self.recruitNode:setPosition(40, G_getH(self.bgLayer) - 80)
	end
	self.recruitNode:removeAllChildrenWithCleanup(true)
	
	local openCall = function()
        crazytankVoApi:openShopDialog(self.layerNum + 1)
	end	

	--培养
	do
		local propBg = G_addScale9Sp2(self.recruitNode, ccp(0, 0), "crazytank_mount_propbg.png", CCRect(10, 10, 1, 1),
	     					CCSizeMake(120, 30), { callFun =openCall , touchNum = 10, clickWait=true,layerNum = self.layerNum, anchorCcp = ccp(0, 0.5)})
		G_addSp3(propBg, ccp(0, G_getH(propBg) * 0.5 + 1), "crazytank_p11.png", { scale = 0.45, anchorCcp = ccp(0.5, 0.5)})
		--加号
		G_addSp3(propBg, ccp(G_getW(propBg) - 2, G_getH(propBg) * 0.5 ), "crazytank_addres.png", { anchorCcp = ccp(1, 0.5)})

		--数量
		local propNum = crazytankVoApi:getPropNum("p11")
	    G_addLb(propBg, ccp(G_getW(propBg) * 0.5 + 5 , G_getH(propBg) * 0.5), FormatNumber(propNum), 22, {anchorCcp = ccp(0.5, 0.5)})
	end

    --招募
	do
		local propBg = G_addScale9Sp2(self.recruitNode, ccp(150, 0), "crazytank_mount_propbg.png", CCRect(10, 10, 1, 1),
	     					CCSizeMake(120, 30), {callFun =openCall , clickWait=true,touchNum = 10, layerNum = self.layerNum, anchorCcp = ccp(0, 0.5)})
		G_addSp3(propBg, ccp(0, G_getH(propBg) * 0.5 + 1), "crazytank_p10.png", { scale = 0.45, anchorCcp = ccp(0.5, 0.5)})
		--加号
		G_addSp3(propBg, ccp(G_getW(propBg) - 2, G_getH(propBg) * 0.5 ), "crazytank_addres.png", { anchorCcp = ccp(1, 0.5)})
		--数量
		local propNum = crazytankVoApi:getPropNum("p10")
	    G_addLb(propBg, ccp(G_getW(propBg) * 0.5 + 5 , G_getH(propBg) * 0.5), FormatNumber(propNum), 22, {anchorCcp = ccp(0.5, 0.5)})
	end
end

function crazytankMountDialog:removeMnyBtnRedTip( )
	self.mnyBtn = nil
	self.mnyRedTip = nil
end

function crazytankMountDialog:refreshRedTip( )
	
	local heroMnuFullTip = crazytankVoApi:getHeroMnyFullTipType()
	if self.mnyBtn then
		if heroMnuFullTip then
			if self.mnyRedTip and tolua.cast(self.mnyRedTip, "CCSprite") then
				self.mnyRedTip:setVisible(true)
			else
				local mnyRedTip = G_addSp3(self.mnyBtn,ccp(82,26), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
				self.mnyRedTip = mnyRedTip
			end
		else
			if self.mnyRedTip and tolua.cast(self.mnyRedTip, "CCSprite") then
				self.mnyRedTip:setVisible(false)
			end
		end
	end

	local isHeroShowGetMountFreeUse = crazytankVoApi:isShowGetMountFreeTip( )
	if self.heroMountLb and tolua.cast(self.heroMountLb, "CCLabelTTF") then
		if isHeroShowGetMountFreeUse then
			if self.mountFreeTip then
				self.mountFreeTip:setVisible(true)
			else
				local lbW,lbH = G_getW(self.heroMountLb), G_getH(self.heroMountLb)
				local mountFreeTip = G_addSp3(self.heroMountLb,ccp(lbW,lbH - 3), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5),scale = 0.7})
				self.mountFreeTip = mountFreeTip
			end
		else
			if self.mountFreeTip and tolua.cast(self.mountFreeTip, "CCSprite") then
				self.mountFreeTip:removeFromParentAndCleanup(true)
				self.mountFreeTip = nil
			end
		end
	end
end

function crazytankMountDialog:tick()
	self:refreshRedTip()
end

return crazytankMountDialog