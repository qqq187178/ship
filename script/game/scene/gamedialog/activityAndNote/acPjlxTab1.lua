acPjlxTab1 = commonDialog:new()

function acPjlxTab1:new()
    local nc = {}
    setmetatable(nc,self)
    self.__index = self
    nc.itemData={}

    return nc
end

function acPjlxTab1:init(layerNum,parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent

    self.selectTb = {}
    self:initTableView()
    return self.bgLayer
end

function acPjlxTab1:initTableView()

    local vo = acPjlxVoApi:getAcVo()
    local cfg = vo.acCfg

    local titlebgstr = "ac_pjlx_tab1_banner.png"
    if vo and vo.version >= 2 then 
        titlebgstr = "ac_pjlx_tab1_banner_v"..vo.version..".png"
        if  vo.version == 6 then
            titlebgstr = "ac_pjlx_tab1_banner_v5.png"
        end
    end
    --底部光线
    local titleBkg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight - 210), titlebgstr, {anchorCcp=ccp(0.5,0.5), childNum=-10})

    --活动时间
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),22)
	acLabel:setAnchorPoint(ccp(0.5, 0))
	acLabel:setColor(ccc3(168, 236, 249))
	acLabel:setPosition(titleBkg:getContentSize().width/2, titleBkg:getContentSize().height/2 + 30)
    titleBkg:addChild(acLabel)

    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.acEt - 86400)
	local timeLabel = GetTTFLabel(timeStr,22)
    timeLabel:setAnchorPoint(ccp(0.5,0))
    timeLabel:setColor(ccc3(254, 254, 254))
	timeLabel:setPosition(ccp(titleBkg:getContentSize().width/2, titleBkg:getContentSize().height/2 + 5))
    titleBkg:addChild(timeLabel)
    --info按钮
    local infoKey = "ac_pjlx_tab1_info"
    local strKeyTb 
    if vo.version >= 5 then
        strKeyTb = {"ac_pjlx_tab1_v5_info1", "ac_pjlx_tab1_v5_info2", nil, nil, "ac_pjlx_tab1_v5_info5"}
    end
    if vo.version == 7 then
        strKeyTb = {"ac_pjlx_tab1_v7_info1", "ac_pjlx_tab1_v7_info2", nil, nil, "ac_pjlx_tab1_v7_info5"}
    end
    if vo.version == 8 then
        strKeyTb = {"ac_pjlx_tab1_v8_info1", "ac_pjlx_tab1_v8_info2", nil, nil, "ac_pjlx_tab1_v8_info5"}
    end
    if vo.version == 9 then
        strKeyTb = {"ac_pjlx_tab1_v9_info1", "ac_pjlx_tab1_v9_info2", nil, nil, "ac_pjlx_tab1_v9_info5"}
    end
    if vo.version == 10 then
        strKeyTb = {"ac_pjlx_tab1_v10_info1", "ac_pjlx_tab1_v10_info2", nil, nil, "ac_pjlx_tab1_v10_info5"}
    end
    if vo.version == 11 then
        strKeyTb = {"ac_pjlx_tab1_v11_info1", "ac_pjlx_tab1_v11_info2", nil, nil, "ac_pjlx_tab1_v11_info5"}
    end
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth - 40, titleBkg:getPositionY() + 30), 5, infoKey, {childNum=5, anchorCcp=ccp(1, 0.5), paramTb={{},{},{},{cfg.srScoreLimit}}, strKeyTb=strKeyTb})

    -- 两个代币图标
    local coinY = titleBkg:getContentSize().height/2 - 22
    local coinXTb = {150, 350}
    local coinCfg = cfg.scoreItem
    for k, v in pairs(coinCfg) do
        local itemKey = string.sub(v, 6)
        local pData = {pjlx={}}
        pData["pjlx"][itemKey]=1
        local itemInfo = FormatItem(pData)[1]
        self.itemData[k] = itemInfo
        local itemNum = vo["pjlx_"..itemKey]
        local itemIcon = G_addItem(titleBkg, self.layerNum, ccp(coinXTb[k], coinY), 50, itemInfo, {isNoBg=true,isHideInfoPanelNum =true})

        self["lb"..k] = G_addLb(titleBkg, ccp(itemIcon:getPositionX()+itemIcon:getContentSize().width, coinY), itemNum, 22)
    end


    local cellH = G_VisibleSizeHeight-165 - G_is5x(90,0)
    local len = 1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(G_VisibleSizeWidth, cellH), callFun, callFun2, cellH, len)
    
end

function acPjlxTab1:tvHandler(cell,idx,cellH)
    local vo = acPjlxVoApi:getAcVo()
    local cfg = vo.acCfg
    
    local sy = cellH-20

    local function callFun()
        self:updateUI()
    end

    local function clkHandler(a,b,tag)
        --if acPjlxVoApi:isShowGift(tag)==false then
            local td = acPjlxShowDialog:new()
            td:init(self.layerNum+1, callFun, tag)
       -- end
    end
    local bkg1str = "ac_pjlx_tab1_small_1.png"
    if vo and vo.version >= 2 then 
        bkg1str = "ac_pjlx_tab1_small_v"..vo.version.."_1.png"
    end
    local bkg1 = G_addSp(cell, ccp(315, sy/2 + 15), bkg1str, {anchorCcp=ccp(1,0), layerNum=self.layerNum, callFun=clkHandler, tag=1})
    self:addCard(bkg1, 1)
    local bkg2str = "ac_pjlx_tab1_small_2.png"
    if vo and vo.version >= 2 then 
        bkg2str = "ac_pjlx_tab1_small_v"..vo.version.."_2.png"
    end
    local bkg2 = G_addSp(cell, ccp(325, sy/2 + 15), bkg2str, {anchorCcp=ccp(0,0), layerNum=self.layerNum, callFun=clkHandler, tag=2})
    self:addCard(bkg2, 2)
    local bkg3str = "ac_pjlx_tab1_small_3.png"
    if vo and vo.version >= 2 then 
        bkg3str = "ac_pjlx_tab1_small_v"..vo.version.."_3.png"
    end

    local bkg3 = G_addSp(cell, ccp(315, sy /2 + 10), bkg3str, {anchorCcp=ccp(1,1), layerNum=self.layerNum, callFun=clkHandler, tag=3})
    self:addCard(bkg3, 3)
    local bkg4str = "ac_pjlx_tab1_small_4.png"
    if vo and vo.version >= 2 then 
        bkg4str = "ac_pjlx_tab1_small_v"..vo.version.."_4.png"
    end
    local bkg4 = G_addSp(cell, ccp(325, sy/2 + 10), bkg4str, {anchorCcp=ccp(0,1), layerNum=self.layerNum, callFun=clkHandler, tag=4})
    self:addCard(bkg4, 4)
    if G_VisibleSizeWidth == 640 and G_VisibleSizeHeight == 960 then
        bkg1:setScaleY(0.7)
        bkg2:setScaleY(0.7)
        bkg3:setScaleY(0.7)
        bkg4:setScaleY(0.7)
    end

    
end

function acPjlxTab1:addCard(bkg1, idx)
    local vo = acPjlxVoApi:getAcVo()
    local cfg = vo.acCfg
    local info = vo.rankingList["r"..idx] and vo.rankingList["r"..idx][1] or {}

    local function giftHandler()
		local sDialog = acPjlxRewardSmallDialog:new()
		sDialog:init(self.layerNum + 1, idx)
    end

    local function rankHandler()
		local sDialog = acPjlxRankSmallDialog:new()
		sDialog:init(self.layerNum + 1, idx)
    end

    local bkgW = bkg1:getContentSize().width
    local bkgH = bkg1:getContentSize().height
    --小标题
    local titleStr = getlocal("ac_pjlx_small_title_"..idx)
    local lbPos = ccp(15, bkg1:getContentSize().height- 20)
    if vo and vo.version >= 5 then
        titleStr = getlocal("ac_pjlx_v"..vo.version.."_small_title_"..idx)
        if vo.version == 6 then
            titleStr = getlocal("ac_pjlx_v5_small_title_"..idx)
        end
    end
    local titlelb = G_addLb(bkg1, lbPos, titleStr, G_getLS(24, 22))
    titlelb:setFontName("Helvetica-bold")
    titlelb:setDimensions(CCSizeMake(bkgW - 20, 0))
    titlelb:setHorizontalAlignment(kCCTextAlignmentLeft)
    if vo and vo.version == 5 then
        titlelb:setAnchorPoint(ccp(0.5, 0.5))
        titlelb:setPosition(ccp(G_getW(bkg1)/2, G_getH(bkg1) - 20))
        titlelb:setHorizontalAlignment(kCCTextAlignmentCenter)

        G_addSp(bkg1, ccp(G_getW(bkg1)*0.5, 260), "ac_pjlx_v5_shipSp_"..idx..".png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    end
    --分数
    local scoreStr = info[3] or 0
    local lb2 = G_addLb(bkg1, ccp(5,5), getlocal("ac_pjlx_num_paodan",{scoreStr}), G_getLS(18,16), {anchorCcp=ccp(0,0), childNum=3})
    lb2:setColor(ccc3(221,221,221))
    --名字
    local nameStr = info[4] or getlocal("ac_pjlx_no_one")
    local lb3 = G_addWrapLb(bkg1, ccp(5,lb2:getContentSize().height+5), getlocal("ac_pjlx_first_one",{1,nameStr}), G_getLS(18,16), 180, {anchorCcp=ccp(0, 0), childNum=3, lbType="left"})
    lb3:setColor(ccc3(221,221,221))

    local btnY = 110
    if vo and vo.version == 5 or vo.version == 6 then
        btnY = 55
    end

    local gift1 = G_addBtn(bkg1, self.layerNum, ccp(bkgW-10, btnY), "", "ac_pjlx_tab1_btn_gift.png", "ac_pjlx_tab1_btn_gift.png", giftHandler, {anchorCcp=ccp(1,1), childNum=3, scale=0.8, touchNum = 5})
    local rank1 = G_addBtn(bkg1, self.layerNum, ccp(bkgW-60, btnY), "", "ac_pjlx_tab1_btn_rank.png", "ac_pjlx_tab1_btn_rank.png", rankHandler, {anchorCcp=ccp(1,1), childNum=3, scale=0.8, touchNum = 5})
end

function acPjlxTab1:updateUI()
    local acVo = acPjlxVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            if self:checkCanRefresh() == true then
                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end

        for i = 1, 2, 1 do
            if self["lb"..i] and tolua.cast(self["lb"..i],"CCLabelTTF") then
                local itemKey = self.itemData[i].key
                local itemNum = acVo["pjlx_"..itemKey]
                self["lb"..i]:setString(itemNum)
            end
        end
    end
end

function acPjlxTab1:dispose()
    self.itemData = nil
    self.lb1 = nil 
    self.lb2 = nil 
    self.layerNum = nil
    self.parent = nil
    self.tv = nil 
    self.selectTb = nil
    if self.bgLayer ~= nil  and tolua.cast(self.bgLayer,"CCLayer") then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer=nil
	end
	self = nil
end