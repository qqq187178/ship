--[[
	历史数据
]]
local historyRankDialog = class("historyRankDialog", smallDialog:new() )

function historyRankDialog:ctor(layerNum, rankList, cfg)
    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum
    self.rankList = rankList or {}
    self.cfg = cfg
  	local titleStr = getlocal("lldj_chal_history_rank1")
    local titleSize = G_getLS(30, 25)
    local size = CCSizeMake(590,800)

    local function closeCallBack()
        self:close()
    end
    local dialogBg,titleBg,titleLb,closeBtnItem,closeBtn = G_getNewDialogBg(size,titleStr,titleSize,nil,self.layerNum,true,closeCallBack,nil)
    self.titleLb = titleLb
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(size.width,size.height)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    local function touchLuaSpr()
        -- self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);

    local title2=GetTTFLabelWrap(titleStr2,22,CCSize(self.bgSize.width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    title2:setAnchorPoint(ccp(0,1))
    title2:setPosition(30,self.bgSize.height-80)
    self.bgLayer:addChild(title2)

    sceneGame:addChild(self.dialogLayer,self.layerNum)

 
	local posY = self.bgSize.height - 80
    --页签按钮 排行榜 奖励
    self.tabBtnMap={}
	local aBtn = G_addSp(self.bgLayer,ccp( self.bgSize.width * 0.5 - 0.5, posY),"new_info_btn.png", 
			{ anchorCcp = ccp(1, 1), layerNum = self.layerNum, callFun = function()
				if not G_checkClickEnable() then
					do return end
				else
					base.setWaitTime = G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)

				self:onClickTab(1)
			end} )
    local scaleX = (self.bgSize.width * 0.5 - 4) / G_getW(aBtn)
    local aStr = getlocal("lldj_jjc_rank_a")
    if self.cfg == 2 then 
        aStr = getlocal("lldj_theme_name_3")
    end
    local aLb = G_addLb(aBtn, ccp(G_getW(aBtn,true)* 0.5, G_getH(aBtn) * 0.5),
            			aStr, G_getLS(25, 21),
            			{ scaleX = 1/ scaleX, anchorCcp = ccp(0.5, 0.5)})
    aBtn:setScaleX(scaleX)

	local bBtn = G_addSp(self.bgLayer,ccp( self.bgSize.width * 0.5 - 0.5, posY),"new_info_btn.png", 
			{ anchorCcp = ccp(0, 1), layerNum = self.layerNum, callFun = function()
				if not G_checkClickEnable() then
					do return end
				else
					base.setWaitTime = G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)			
				self:onClickTab(2)
			end })
    local bStr = getlocal("lldj_jjc_rank_b")
    if self.cfg == 2 then 
        bStr = getlocal("lldj_theme_name_6")
    end
    local bLb = G_addLb(bBtn, ccp(G_getW(bBtn, true)* 0.5, G_getH(bBtn) * 0.5),
       					bStr, G_getLS(25, 21),
        				{ scaleX = 1/ scaleX, anchorCcp = ccp(0.5, 0.5)})
    bBtn:setScaleX(scaleX)
    self.tabBtnMap[1] = {}
    self.tabBtnMap[1].btn = aBtn
    self.tabBtnMap[1].lb = aLb
    self.tabBtnMap[2] = {}
    self.tabBtnMap[2].btn = bBtn
    self.tabBtnMap[2].lb = bLb

    --标题
    posY = posY - G_getH(bBtn) - 5
    local scaleY = 1.2
    local scaleX = 0.98
   	local titleSp = G_addSp(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, posY), 
   						"lldj_jjc_titleBg.png",{ scaleY = scaleY, scaleX = scaleX, anchorCcp=ccp(0.5, 1)})
    --排名
    local lb = G_addWrapLb(titleSp, ccp( G_getW(titleSp) * 0.1, G_getH(titleSp) * 0.5), 
    		getlocal("alliance_scene_rank"), G_getLS(20, 16), 150, 
            {bold = true, lbType = "center", anchorCcp = ccp(0.5, 0.5)} )
    lb:setScaleY(1 /scaleY)
    lb:setScaleX(1 /scaleX)
    --服务器-玩家名称
    local lb = G_addWrapLb(titleSp, ccp( G_getW(titleSp) * 0.38, G_getH(titleSp) * 0.5), 
    		getlocal("lldj_jjc_rank_serverName"), G_getLS(20, 16), 200, 
            {bold = true, lbType = "center", anchorCcp = ccp(0.5, 0.5)} )
    lb:setScaleY(1 /scaleY)
    lb:setScaleX(1 /scaleX)
    --系统强度
    local lb = G_addWrapLb(titleSp, ccp( G_getW(titleSp) * 0.68, G_getH(titleSp) * 0.5), 
    		getlocal("rcenter_systemPower"), G_getLS(20, 16), 200, 
            {bold = true, lbType = "center", anchorCcp = ccp(0.5, 0.5)} )
    lb:setScaleY(1 /scaleY)
    lb:setScaleX(1 /scaleX)
    --积分
    local lb = G_addWrapLb(titleSp, ccp( G_getW(titleSp) * 0.9, G_getH(titleSp) * 0.5), 
    		getlocal("serverwar_point"), G_getLS(20, 16), 150, 
            {bold = true, lbType = "center", anchorCcp = ccp(0.5, 0.5)} )
	lb:setScaleY(1 /scaleY)
	lb:setScaleX(1 /scaleX)
    --列表
    self.curShowList = {}
    --创建列表
    local tvWidth = self.bgSize.width
    local tvHeight =posY - G_getH(titleSp, true) - 10
    local tvSize = CCSizeMake(tvWidth, tvHeight)
    local cellSize =  CCSizeMake( tvWidth, 50) 
    self.tv = G_createTableView(tvSize, handler(self, self.getCellNum), cellSize, 
    					handler(self,self.tableCellAtIndex))
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 5)
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(self.tv)   

    --两个箭头
	self.leftBtn = G_addSp(self.bgLayer,ccp(-40, tvHeight * 0.5),"lldj_rank_arr.png", 
			{ anchorCcp = ccp(0, 0.5), flipX = true, layerNum = self.layerNum, callFun = function()
				if not G_checkClickEnable() then
					do return end
				else
					base.setWaitTime = G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)
				self:changeProgress(1) --去第一个榜
			end} )
	--向右
	self.rightBtn = G_addSp(self.bgLayer,ccp( self.bgSize.width + 40, tvHeight * 0.5),"lldj_rank_arr.png", 
			{ anchorCcp = ccp(1, 0.5), layerNum = self.layerNum, callFun = function()
				if not G_checkClickEnable() then
					do return end
				else
					base.setWaitTime = G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)			
				self:changeProgress(2)--去第二个
			end })

	self:changeProgress(1)
    self:onClickTab(1) 
end

function historyRankDialog:getCellNum()
	return #(self.curShowList[self.selectTabIdx] or {})
end

--切换进度
function historyRankDialog:changeProgress(progressIdx)
	progressIdx = progressIdx or 1
	self.progressIdx = progressIdx

	local titleStr = getlocal("lldj_chal_history_rank" .. self.progressIdx)
	self.titleLb:setString(titleStr)
	if self.progressIdx == 1 then --显示右箭头
		self.leftBtn:setVisible(false)
		self.rightBtn:setVisible(true)
	else --显示左箭头
		self.leftBtn:setVisible(true)
		self.rightBtn:setVisible(false)
	end

	self.curShowList = self.rankList[self.progressIdx] or {}

    self:refreshPage()	
end

--刷新页面
function historyRankDialog:refreshPage()
	-- local recordPoint=self.tv:getRecordPoint()
	self.tv:reloadData()
	-- self.tv:recoverToRecordPoint(recordPoint)	
end

--切换A B 榜
function historyRankDialog:onClickTab( tabIdx )
    if next(self.tabBtnMap) then
        if self.selectTabIdx and self.selectTabIdx == tabIdx then
            --这次选择与上次一样
            return
        end
        self.selectTabIdx = tabIdx
        for id, info in pairs(self.tabBtnMap) do
            if tabIdx == id then --选中
                if info.btn and not tolua.isnull(info.btn) then
                	local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("new_info_btn.png")
                    info.btn:setDisplayFrame(frame)
                end
                if info.lb and not tolua.isnull(info.lb) then
                    info.lb:setColor(ccc3(255,255,255))
                end
            else --没选中
                if info.btn and not tolua.isnull(info.btn) then
                	local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("new_info_btn.png")
                    info.btn:setDisplayFrame(frame)
                end
                if info.lb and not tolua.isnull(info.lb) then
                    info.lb:setColor(ccc3(27,111,87))
                end
            end
        end

        self:refreshPage()
    end
end

function historyRankDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
	local index = idx + 1
	local info = (self.curShowList[self.selectTabIdx] or {})[index]

    local bg = nil
    if index % 2 == 1 then --暗色
        bg = CCNode:create()
        bg:setAnchorPoint(ccp(0.5, 0))
        bg:setContentSize(cSize)
        bg:setPosition( cSize.width * 0.5, 0 )
        cell:addChild(bg)
    else --亮色 
    	bg = G_addScale9Sp(cell, ccp(cSize.width * 0.5, 0), "BlackAlphaBg.png",
    		 		CCRect(4, 4, 2, 2), cSize,{anchorCcp=ccp(0.5, 0)} )
    end

    --1号位:uid
    --2号位:服id
    --3号位:名字
    --4号位:头像
    --5号位:积分
    if info then 
        --排名
        local rankStr = index
        local lb = G_addWrapLb(bg, ccp( G_getW(bg) * 0.1, G_getH(bg) * 0.5), 
                rankStr, G_getLS(20, 16), 150, 
                {bold = true, lbType = "center", anchorCcp = ccp(0.5, 0.5)} )

        --服务器-玩家名称
        local serName = GetServerNameByID(info[2] or 1 , true) --服务器名字      
        local sysName = serName .. "-" .. (info[3] or "")
        local lb = G_addWrapLb(bg, ccp( G_getW(bg) * 0.38, G_getH(bg) * 0.5), 
                sysName, G_getLS(20, 16), 200, 
                {bold = true, lbType = "center", anchorCcp = ccp(0.5, 0.5)} )

        --系统强度
        local strengthStr = FormatNumber((info[6] or 0)) 
        local lb = G_addWrapLb(bg, ccp( G_getW(bg) * 0.68, G_getH(bg) * 0.5), 
                strengthStr, G_getLS(20, 16), 200, 
                {bold = true, lbType = "center", anchorCcp = ccp(0.5, 0.5)} )

        --积分
        local scoreStr = FormatNumber((info[5] or 0)) 
        local lb = G_addWrapLb(bg, ccp( G_getW(bg) * 0.9, G_getH(bg) * 0.5), 
                scoreStr, G_getLS(20, 16), 150, 
                {bold = true, lbType = "center", anchorCcp = ccp(0.5, 0.5)} )
    end
end

return historyRankDialog