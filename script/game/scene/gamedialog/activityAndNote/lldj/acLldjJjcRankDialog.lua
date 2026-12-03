--[[
	竞技场里排行榜
]]

acLldjJjcRankDialog = commonDialog:new()
function acLldjJjcRankDialog:new(ranklist)
    local nc = {
    }
    setmetatable(nc, self)
    self.__index = self
    

    nc.ranklist = ranklist or {}
    return nc
end

function acLldjJjcRankDialog:initTableView()
    self:initMain()
end

function acLldjJjcRankDialog:dispose()

end

function acLldjJjcRankDialog:initMain()
    self.panelLineBg:setVisible(false)

    self.bgSize=CCSizeMake(G_SW,G_SH)
    self.voApi = acLldjVoApi
    self.shopData = self.voApi:getVo():getShopData()
    --页面自定义UI放在 self.panel 上
    if self.panel and not tolua.isnull(self.panel) then
        self.panel:removeFromParentAndCleanup(true)
    end
    self.panel = CCNode:create()
    self.panel:setAnchorPoint(ccp(0.5, 0))
    self.panel:setContentSize(CCSizeMake(G_SW,G_SH))
    self.panel:setPosition( self.bgSize.width * 0.5, 0 )
    self.bgLayer:addChild(self.panel)

    local posY = self.bgSize.height - 80
    --加一个底图
    -- G_addScale9Sp(self.panel, ccp(0, posY), "BlackAlphaBg.png", CCRect(3, 3, 1, 1), self.bgSize,{anchorCcp=ccp(0, 1)} )
    self.startY = posY

    local cfg=acLldjVoApi:getCfg().yl
    self.tabIdxTb={cfg[1].zt[1], cfg[2].zt[1], 3}

    self:showRankPage()
end

--排行榜
function acLldjJjcRankDialog:showRankPage()
    self.selectTabRankIdx = nil
    local posY = self.startY
    local centerX = self.bgSize.width * 0.5
    local page = CCNode:create()
    page:setAnchorPoint(ccp(0.5, 0))
    page:setContentSize(CCSizeMake(self.bgSize.width, posY))
    page:setPosition( centerX, 0  )
    self.panel:addChild(page,9)

    -- G_addScale9Sp(page, ccp(0, posY), "BlackAlphaBg.png", CCRect(4, 4, 2, 2), self.bgSize,{ opacity = 170, anchorCcp=ccp(0, 1)} )

    --banner
    -- local bannerSp = G_addSp(page, ccp(centerX, posY), "lldj_jjc_rank_banner.png",{ anchorCcp=ccp(0.5, 1)})

    local bannerSp=G_addSp_noPlist(page, "public/lldj/acLldj_rank_banner.jpg", ccp(0, posY), {anchorCcp = ccp(0, 1), childNum=0})

    --前三名的节点
    self.headMap = {}
    local bannerCenterX = G_getW(bannerSp) * 0.5
    local headY = G_getH(bannerSp) * 0.5
    --1111111
    local node = CCNode:create()
    node:setPosition(bannerCenterX, headY + 100)
    bannerSp:addChild(node,2)
    self.headMap[1] = node
    --222222
    local node = CCNode:create()
    node:setPosition(bannerCenterX - 200, headY -7)
    bannerSp:addChild(node,2)
    self.headMap[2] = node    
    --333333
    local node = CCNode:create()
    node:setPosition(bannerCenterX + 200, headY -7)
    bannerSp:addChild(node,2)
    self.headMap[3] = node

    --提示
    local function showRuleInfo()
        G_showInfoTips(self.layerNum, 5, "lldj_jjcrank_i_", {{},{acLldjVoApi:getCfg().Jk}})
    end
    G_createBotton(page,ccp( self.bgSize.width  - 25, posY - 27 ),nil,"new_info_btn.png","new_info_btn.png","new_info_btn.png",showRuleInfo, 
                        1, -(self.layerNum - 1) * 20 - 5, 10, nil, ccp(1, 1))

    --排名奖励
    local preCfg = self.voApi:getVo():getPreviewCfg()
    local function clickRankReward()
        if preCfg then
            local infoList = preCfg.pre[self.selectTabRankIdx]
            self.voApi:openRankPreview(self.layerNum + 1, infoList, 2, self.selectTabRankIdx)
        end
    end
    local rankRewardBtn = G_createBotton(bannerSp,ccp( G_getW(bannerSp) - 50, 60 ),nil,
                        "acLldj_main_btn_reward.png","acLldj_main_btn_reward.png","acLldj_main_btn_reward.png",clickRankReward, 
                        1, -(self.layerNum - 1) * 20 - 5, 10, nil, ccp(1, 0))
    G_addLb(rankRewardBtn, ccp(G_getW(rankRewardBtn, true)* 0.5, -10),
        getlocal("arena_rankReward"), G_getLS(20, 17),{ anchorCcp = ccp(0.5, 0)})

    -- local curTid = self.voApi:getCurrentTheme().selectThemeIdx
    -- local preCfg = self.voApi:getVo():getPreviewCfg(curTid)

    --A榜 B榜 AB榜
    self.tabBtnRankMap={} --所有排行榜的页签按钮
	local aBtn = G_addSp(bannerSp,ccp( bannerCenterX - 101, 0),"acLldj_rank_btn2.png", 
			{ anchorCcp = ccp(1, 1), childNum = 1, layerNum = self.layerNum, callFun = function()
				if not G_checkClickEnable() then
					do return end
				else
					base.setWaitTime = G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)

                acLldjVoApi:getRank(self.tabIdxTb[1], function(ranklist)
                    self.ranklist=ranklist     
                    
                    self:onClickRankTab(1)
                end)
			end} )

    local cfg = self.voApi:getVo().cfg
    local titleTb = acLldjVoApi:getThemeTitleTb()
    local aStr = titleTb[1]
    local aLb = G_addLb(aBtn, ccp(G_getW(aBtn,true)* 0.5, G_getH(aBtn) * 0.5),
            			aStr, G_getLS(22, 18),
            			{ anchorCcp = ccp(0.5, 0.5)})

	local bBtn = G_addSp(bannerSp,ccp( bannerCenterX, 0),"acLldj_rank_btn2.png", 
			{ anchorCcp = ccp(0.5, 1),childNum = 1,  layerNum = self.layerNum, callFun = function()
				if not G_checkClickEnable() then
					do return end
				else
					base.setWaitTime = G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)			
				acLldjVoApi:getRank(self.tabIdxTb[2], function(ranklist)
                    self.ranklist=ranklist     
                    
                    self:onClickRankTab(2)
                end)
			end })
    local bStr = titleTb[2]
    local bLb = G_addLb(bBtn, ccp(G_getW(bBtn, true)* 0.5, G_getH(bBtn) * 0.5),
       					bStr, G_getLS(22, 18),
        				{ anchorCcp = ccp(0.5, 0.5)})

	local abBtn = G_addSp(bannerSp,ccp( bannerCenterX + 101, 0),"acLldj_rank_btn2.png", 
			{ anchorCcp = ccp(0, 1), childNum = 1, layerNum = self.layerNum, callFun = function()
				if not G_checkClickEnable() then
					do return end
				else
					base.setWaitTime = G_getCurDeviceMillTime()
				end
				PlayEffect(audioCfg.mouseClick)			
				acLldjVoApi:getRank(self.tabIdxTb[3], function(ranklist)
                    self.ranklist=ranklist     
                    
                    self:onClickRankTab(3)
                end)
			end })

    local abLb = G_addLb(abBtn, ccp(G_getW(abBtn, true)* 0.5, G_getH(abBtn) * 0.5),
                        titleTb[3], G_getLS(22, 18),
        				{ anchorCcp = ccp(0.5, 0.5)})

    self.tabBtnRankMap[1] = {}
    self.tabBtnRankMap[1].btn = aBtn
    self.tabBtnRankMap[1].lb = aLb
    self.tabBtnRankMap[2] = {}
    self.tabBtnRankMap[2].btn = bBtn
    self.tabBtnRankMap[2].lb = bLb
    self.tabBtnRankMap[3] = {}
    self.tabBtnRankMap[3].btn = abBtn
    self.tabBtnRankMap[3].lb = abLb

    --tv的背景
    local bgWidth = G_getW(abBtn) * 3 + 10
    local bgHeight = posY - G_getH(bannerSp) - 60 - 20

    local tvBg = G_addScale9Sp(bannerSp, ccp(bannerCenterX, -80), "BlackAlphaBg.png",
    		 		CCRect(4, 4, 2, 2), CCSizeMake(bgWidth, bgHeight),{anchorCcp=ccp(0.5, 1)} )

    --标题
    local scaleY = 1.2
   	local titleSp = G_addSp(tvBg, ccp(G_getW(tvBg) * 0.5, bgHeight - 10), 
   						"lldj_jjc_titleBg.png",{ scaleY = scaleY, anchorCcp=ccp(0.5, 1)})
    --排名
    local lb = G_addWrapLb(titleSp, ccp( G_getW(titleSp) * 0.1, G_getH(titleSp) * 0.5), 
    		getlocal("alliance_scene_rank"), G_getLS(20, 16), 150, 
            {bold = true, lbType = "center", anchorCcp = ccp(0.5, 0.5)} )
    lb:setScaleY(1 /scaleY)
    --服务器-玩家名称
    local lb = G_addWrapLb(titleSp, ccp( G_getW(titleSp) * 0.5, G_getH(titleSp) * 0.5), 
    		getlocal("lldj_jjc_rank_serverName"), G_getLS(20, 16), 300, 
            {bold = true, lbType = "center", anchorCcp = ccp(0.5, 0.5)} )
    lb:setScaleY(1 /scaleY)
    --系统强度
    -- local lb = G_addWrapLb(titleSp, ccp( G_getW(titleSp) * 0.68, G_getH(titleSp) * 0.5), 
    -- 		getlocal("lldj_sys_strength_rank"), G_getLS(20, 16), 200, 
    --         {bold = true, lbType = "center", anchorCcp = ccp(0.5, 0.5)} )
    -- lb:setScaleY(1 /scaleY)
    --积分
    local lb = G_addWrapLb(titleSp, ccp( G_getW(titleSp) * 0.9, G_getH(titleSp) * 0.5), 
    		getlocal("serverwar_point"), G_getLS(20, 16), 150, 
            {bold = true, lbType = "center", anchorCcp = ccp(0.5, 0.5)} )
	lb:setScaleY(1 /scaleY)

    self.tvPy=G_getPy(titleSp) - G_getH(titleSp) - 10-50

	--玩家自己的排名
    self.selfBgPosX = G_getW(tvBg) * 0.5
	local selfBg = G_addSp(tvBg, ccp(self.selfBgPosX, 10), 
   						"lldj_jjc_rank_item.png",{scaleY = scaleY, anchorCcp=ccp(0.5, 0)})
    self.selfBg = selfBg
    --排名
    local selfRankStr = " "
    local lb = G_addWrapLb(selfBg, ccp( G_getW(selfBg) * 0.1, G_getH(selfBg) * 0.5), 
    		selfRankStr, G_getLS(20, 16), 150, 
            {bold = true, lbType = "center", fColor = ccc3(236,213,128),anchorCcp = ccp(0.5, 0.5)} )
	lb:setScaleY(1 /scaleY)
    self.myRankLb = lb --自己排名
    --服务器-玩家名称
    local selfSysName = " "
    local lb = G_addWrapLb(selfBg, ccp( G_getW(selfBg) * 0.5, G_getH(selfBg) * 0.5), 
    		selfSysName, G_getLS(20, 16), 300, 
            {bold = true, lbType = "center", fColor = ccc3(236,213,128), anchorCcp = ccp(0.5, 0.5)} )
  	lb:setScaleY(1 /scaleY)
    self.mySysName = lb
    --系统强度
 --    local selfStr = " "
 --    local lb = G_addWrapLb(selfBg, ccp( G_getW(selfBg) * 0.68, G_getH(selfBg) * 0.5), 
 --    		selfStr, G_getLS(20, 16), 200, 
 --            {bold = true, lbType = "center", fColor = ccc3(236,213,128), anchorCcp = ccp(0.5, 0.5)} )
	-- lb:setScaleY(1 /scaleY)
    -- self.myStrengthLb = lb
    --积分
    local selfScore = " "
    local lb = G_addWrapLb(selfBg, ccp( G_getW(selfBg) * 0.9, G_getH(selfBg) * 0.5), 
    		selfScore, G_getLS(20, 16), 150, 
            {bold = true, lbType = "center", fColor = ccc3(236,213,128), anchorCcp = ccp(0.5, 0.5)} )
	lb:setScaleY(1 /scaleY)
    self.myScoreLb = lb
    --创建列表
    self.bgWidth = bgWidth
    self.tvBg = tvBg

    local firstIdx=1
    local themeInfo = self.voApi:getCurrentTheme()
    for k,v in pairs(self.tabIdxTb) do
        if v==themeInfo.selectThemeIdx then
            firstIdx=k
        end
    end

    self:onClickRankTab(firstIdx)

    return page
end

function acLldjJjcRankDialog:getRankCellNum()
    local ranklist = self:getCurrentList()
    return math.max(1, #ranklist-3)
end

function acLldjJjcRankDialog:rankTableCellAtIndex(cell, cSize, idx, cellCount)
    local index = idx + 1+3
    local ranklist = self:getCurrentList()
    local info = ranklist[index]
    --1号位:uid
    --2号位:服id
    --3号位:名字
    --4号位:头像
    --5号位:积分
    --6号位:系统强度
    --7号位:头像框
    if info then
        local bg = nil
        if index % 2 == 1 then --暗色
            bg = CCNode:create()
            bg:setAnchorPoint(ccp(0.5, 0))
            bg:setContentSize(cSize)
            bg:setPosition(cSize.width * 0.5, 0 )
            cell:addChild(bg)
        else --亮色 
            bg = G_addScale9Sp(cell, ccp(cSize.width * 0.5, 0), "BlackAlphaBg.png",
                        CCRect(4, 4, 2, 2), cSize,{anchorCcp=ccp(0.5, 0)} )
        end
        --排名
        local rankStr = index
        local lb = G_addWrapLb(bg, ccp( G_getW(bg) * 0.1, G_getH(bg) * 0.5), 
                rankStr, G_getLS(20, 16), 150, 
                {bold = true, lbType = "center", anchorCcp = ccp(0.5, 0.5)} )

        --服务器-玩家名称
        local serName = GetServerNameByID(info[2], true) --服务器名字
        local sysName = serName .. "-" .. info[3] 
        local lb = G_addWrapLb(bg, ccp( G_getW(bg) * 0.5, G_getH(bg) * 0.5), 
                sysName, G_getLS(20, 16), 300, 
                {bold = true, lbType = "center", anchorCcp = ccp(0.5, 0.5)} )

        -- --系统强度
        -- local strengthStr = FormatNumber((info[6]~="" info[6] or 0)) 
        -- local lb = G_addWrapLb(bg, ccp( G_getW(bg) * 0.68, G_getH(bg) * 0.5), 
        --         strengthStr, G_getLS(20, 16), 200, 
        --         {bold = true, lbType = "center", anchorCcp = ccp(0.5, 0.5)} )

        --积分
        local scoreStr = ((info[5] or 0)) 
        local lb = G_addWrapLb(bg, ccp( G_getW(bg) * 0.9, G_getH(bg) * 0.5), 
                scoreStr, G_getLS(20, 16), 150, 
                {bold = true, lbType = "center", anchorCcp = ccp(0.5, 0.5)} )
    end

    -- 刷新前三名
    if index==4 then 
        for k=1,3 do
            info=ranklist[k]
            local headNode = self.headMap[k]
            if headNode and not tolua.isnull(headNode) then 
                --创建头像 
                --头像
                local cupSp = LuaCCScale9Sprite:createWithSpriteFrameName("ladder_top_"..k..".png",CCRect(113,179,2,2),function()end)
                cupSp:setContentSize(CCSizeMake(cupSp:getContentSize().width,cupSp:getContentSize().height+30))
                cupSp:setAnchorPoint(ccp(0.5,0.5))
                cupSp:setPosition(ccp(0,0))
                headNode:addChild(cupSp)

                local rankNameLb=GetTTFLabelWrap(getlocal("serverwar_rank_"..k),24,CCSizeMake(cupSp:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop,"Helvetica-bold")
                rankNameLb:setAnchorPoint(ccp(0.5,1))
                rankNameLb:setPosition(ccp(cupSp:getContentSize().width/2,cupSp:getContentSize().height-15))
                if k==1 then
                    rankNameLb:setColor(ccc3(163,95,15))
                elseif k==2 then
                    rankNameLb:setColor(ccc3(53,81,103))
                elseif k==3 then
                    rankNameLb:setColor(ccc3(112,55,55))
                end
                cupSp:addChild(rankNameLb,1)

                if info==nil then
                    local questionSp = CCSprite:createWithSpriteFrameName("ladder_unkown.png")
                    questionSp:setPosition(cupSp:getContentSize().width/2,cupSp:getContentSize().height-105)
                    cupSp:addChild(questionSp)

                    local noDataLb = GetTTFLabelWrap(getlocal("ladderRank_noRank"),24,CCSizeMake(cupSp:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                    noDataLb:setAnchorPoint(ccp(0.5,1))
                    noDataLb:setPosition(ccp(cupSp:getContentSize().width/2,cupSp:getContentSize().height-200))
                    cupSp:addChild(noDataLb,1)
                else
                    --头像
                    local headId = info[4]
                    if headId then  
                        local headSp =  playerVoApi:getPlayerPhotoSpGroup(info[4],nil,nil,nil,nil,"playerPhoto_defaultBox.png")
                        headSp:setPosition(cupSp:getContentSize().width/2,cupSp:getContentSize().height-105)
                        cupSp:addChild(headSp)
                        headSp:setScale(1.2)
                    end

                    --玩家名字
                    local nameStr = info[3]
                    local serName = GetServerNameByID(info[2], true) --服务器名字
                    local sysName = serName .. "\n" .. info[3] .."\n"..info[5]

                    local noDataLb = GetTTFLabelWrap(sysName,G_getLS(20, 16),CCSizeMake(cupSp:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                    noDataLb:setAnchorPoint(ccp(0.5,1))
                    noDataLb:setPosition(ccp(cupSp:getContentSize().width/2,cupSp:getContentSize().height-170))
                    cupSp:addChild(noDataLb,1)
                end            
            end
        end
    end
end

--获取当前排行榜
function acLldjJjcRankDialog:getCurrentList()
    return self.ranklist
end

--刷新排行榜
function acLldjJjcRankDialog:refreshRankList()
    --删除所以头像
    for k, node in ipairs(self.headMap) do
        if node and not tolua.isnull(node) then 
            node:removeAllChildrenWithCleanup(true)
        end
    end
    -- local recordPoint = self.rankTv:getRecordPoint()
    if self.rankTv and not tolua.isnull(self.rankTv) then 
        self.rankTv:removeFromParentAndCleanup(true)
        self.rankTv = nil
    end

    -- if self.selectTabRankIdx == 3 then 
    --     if self.historyBtn and not tolua.isnull(self.historyBtn) then 
    --         self.historyBtn:setVisible(false)
    --     end
    -- else 
    --     if self.historyBtn and not tolua.isnull(self.historyBtn) then 
    --         self.historyBtn:setVisible(true)
    --     end
    -- end

    if self.selectTabRankIdx == 3 and not self.voApi:getVo():isABOpen() then 
        self.selfBg:setPositionX(10000)
        self.abNoRankTipLb = G_addLb(self.tvBg, ccp(self.selfBgPosX, G_getH(self.tvBg) * 0.5 ),
                getlocal("lldj_chal_ab_no_open"), G_getLS(25, 20), {anchorCcp= ccp(0.5, 0.5)} )
        -- do return end
    else 
        self.selfBg:setPositionX(self.selfBgPosX)
        if self.abNoRankTipLb and not tolua.isnull(self.abNoRankTipLb) then 
            self.abNoRankTipLb:removeFromParentAndCleanup(true)
            self.abNoRankTipLb = nil
        end
    end

    local themeInfo = self.voApi:getCurrentTheme()
    local selfVisi = true
    local tvHeight = self.tvPy
    local tvSy=50
    if themeInfo.selectThemeIdx ~=self.tabIdxTb[self.selectTabRankIdx] then --没生效的主题，隐藏自己的排名
        selfVisi = false
        tvHeight=tvHeight+tvSy
        tvSy=0
    end
    if self.selfBg and not tolua.isnull(self.selfBg) then 
        self.selfBg:setVisible(selfVisi)
    end

    local tvWidth = self.bgWidth
    local tvSize = CCSizeMake(tvWidth, tvHeight)
    local cellSize = CCSizeMake( tvWidth, 50) 
    self.rankTv = G_createTableView(tvSize, handler(self, self.getRankCellNum) , cellSize, handler(self,self.rankTableCellAtIndex))
    self.rankTv:setAnchorPoint(ccp(0, 0))
    self.rankTv:setPosition(0, tvSy)
    self.rankTv:setMaxDisToBottomOrTop(80)
    self.rankTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tvBg:addChild(self.rankTv)

    -- if recordPoint then 
    --     self.rankTv:recoverToRecordPoint(recordPoint) 
    -- end

    --自己的一些信息
    local vo=self.voApi:getVo()
    local myInfo = vo:getABMyInfo()
    local uid = playerVoApi:getUid()
    local name = playerVoApi:getPlayerName()
    local selfIndex = nil --自己的排名
    local ranklist = self:getCurrentList()
    local scoreNum=vo:getMyScore(self.selectTabRankIdx)
    local rankStr=vo:getMyRank(self.selectTabRankIdx)
    
    if rankStr>=9999999 then
        rankStr=getlocal("dimensionalWar_out_of_rank")
    end

    local sysName = Split(base.curServerCfgName, ",")[2] .. "-" .. name --名字
    if selfIndex then 
        rankStr = tostring(selfIndex)
    end
    self.myRankLb:setString(rankStr)
    self.mySysName:setString(sysName)
    self.myScoreLb:setString(scoreNum)
end

function acLldjJjcRankDialog:onClickRankTab(tabIdx)
    if next(self.tabBtnRankMap) then
        if self.selectTabRankIdx and self.selectTabRankIdx == tabIdx then
            --这次选择与上次一样
            return
        end
        self.selectTabRankIdx = tabIdx
        for id, info in pairs(self.tabBtnRankMap) do
            if tabIdx == id then --选中
                if info.btn and not tolua.isnull(info.btn) then
                	local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acLldj_rank_btn1.png")
                    info.btn:setDisplayFrame(frame)
                end
                if info.lb and not tolua.isnull(info.lb) then
                    info.lb:setColor(ccc3(255,255,255))
                end

                self:refreshRankList()
            else --没选中
                if info.btn and not tolua.isnull(info.btn) then
                	local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acLldj_rank_btn2.png")
                    info.btn:setDisplayFrame(frame)
                end
                if info.lb and not tolua.isnull(info.lb) then
                    info.lb:setColor(ccc3(200,200,200))
                end
            end
        end
    end
end

return acLldjJjcRankDialog