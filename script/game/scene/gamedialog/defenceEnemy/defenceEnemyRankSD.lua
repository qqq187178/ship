-- 抵抗叛军 （团内排行数据弹板）
defenceEnemyRankSD=smallDialog:new()

function defenceEnemyRankSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function defenceEnemyRankSD:init(bgSrc, size, layerNum, sData)
    
    self.layerNum=layerNum
    self.mdata = sData.mdata
    self.rankData = sData.rdata

    local function nilFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,CCRect(134,100,2,1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    local function close()
        if G_checkClickEnable()==false then
          do
              return
          end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    -- 关闭按钮
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local tfs = G_getLS(24,20)
    -- 标题
    local titleStr = getlocal("rebelReactor_lb54")
    local titleLb=GetTTFLabelWrap(titleStr,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)
    titleLb:setColor(G_ColorYellowPro)

    local fontSize = G_getLS(20, 16)

    -- 底下的个人数据统计
    local rankTvBgY = self:initTopContent()

    -- 底层背景
    local rankTvBgHeight = rankTvBgY - 20
    local tvBg = G_addScale9Sp(dialogBg, ccp(self.bgSize.width/2, rankTvBgY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.bgSize.width - 4, rankTvBgHeight), {anchorCcp=ccp(0.5, 1)})
    tvBg:setOpacity(180)

    -- 没数据的标签
    local hasNoDataLb = G_addLb(tvBg, getCenterPoint(tvBg), getlocal("serverWarLocal_noData"), fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=1})
    hasNoDataLb:setVisible(#self.rankData <= 0)

    -- 标题头（排名、姓名、积分值）
    local titleH = 60
    local titleY = rankTvBgY - (titleH/2)
    local titleColor = G_ColorBlue

    local rankNumLb=G_addLb(dialogBg, ccp(75, titleY), getlocal("alienMines_rank"), fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=1, fColor=titleColor})
    local NameLb=G_addLb(dialogBg, ccp(self.bgSize.width/2, titleY), getlocal("rebelReactor_lb61"), fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=1, fColor=titleColor})
    local scoreLb=G_addLb(dialogBg, ccp(self.bgSize.width-75, titleY), getlocal("serverwar_point"), fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=1, fColor=titleColor})

    self.tvWidth = self.bgSize.width - 10
    self.cellH = 50

    -- tv
    local tvY = 25
    local tvHeight = rankTvBgY - 25 - titleH
    if #self.rankData > 0 then
        local function callFun(cell,idx,cellH)
            self:tvHandler(cell,idx,cellH)
        end
        local function callFun2(isMoved)
            self.isMoved = isMoved
        end
        self.tv = G_addTv(dialogBg, ccp((self.bgSize.width - self.tvWidth)/2, tvY), self.layerNum, CCSizeMake(self.tvWidth, tvHeight), callFun, callFun2, self.cellH, #self.rankData + 1)
    end

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    return self.dialogLayer
    
end

function defenceEnemyRankSD:tvHandler(cell,idx,cellH)
    local fontSize = G_getLS(20, 16)
    -- playerVoApi:getUid()  
    local titleBgStr = "acDE_rankCellBg.png"
    local backSprie = G_addScale9Sp(cell, ccp(self.tvWidth/2, cellH), titleBgStr, CCRect(22, 22, 1, 1), CCSizeMake(self.tvWidth, cellH), {anchorCcp=ccp(0.5, 1)})
    if idx%2 == 1 then
        backSprie:setOpacity(0)
    end
    
    local centerX,centerY=backSprie:getContentSize().width/2,backSprie:getContentSize().height/2
    local rankData
    
    local rankStr="" -- 排名
    local nameStr="" -- 姓名
    local value=0 -- 积分
    local selfRankNum

    if idx==0 then
        selfRankNum, value = self:getSelfRankNum() -- 自己的排名
        if selfRankNum == 0 then
            rankStr = getlocal("backstage30816")
        else
            rankStr = selfRankNum
        end
        nameStr=G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName())

    else
        rankData=self.rankData[idx]
        if rankData~=nil then
            rankStr=idx
            nameStr=rankData[1] or ""
            value=rankData[2] or 0

        end
    end
    local rankBar -- 特殊的底框
    if idx == 0 then
        rankBar = G_addScale9Sp(backSprie, ccp(0, 0), "acDE_myTroops_titleBg.png", CCRect(340, 16, 1, 1), CCSizeMake(342, cellH), {anchorCcp=ccp(0, 0)})
    end
    -- 排名
    local rankLabel=GetTTFLabel(rankStr,fontSize)
    rankLabel:setAnchorPoint(ccp(0.5,0.5))
    rankLabel:setPosition(70,centerY)
    cell:addChild(rankLabel,2)
    
    local rankSp
    if tonumber(rankStr)==1 then
        rankSp=CCSprite:createWithSpriteFrameName("top1.png")
    elseif tonumber(rankStr)==2 then
        rankSp=CCSprite:createWithSpriteFrameName("top2.png")
    elseif tonumber(rankStr)==3 then
        rankSp=CCSprite:createWithSpriteFrameName("top3.png")
    end
    if rankSp then
        rankSp:setAnchorPoint(ccp(0.5,0.5))
        rankSp:setPosition(ccp(70, centerY))
        rankSp:setScale(cellH/G_getH(rankSp))
        backSprie:addChild(rankSp,3)
        rankLabel:setVisible(false)
    end

    -- 名字
    local nameLabel=GetTTFLabel(nameStr,fontSize)
    nameLabel:setAnchorPoint(ccp(0.5,0.5))
    nameLabel:setPosition(centerX, centerY)
    backSprie:addChild(nameLabel,2)

    -- 积分值
    local valueLabel=GetTTFLabel(FormatNumber(value),fontSize)
    valueLabel:setAnchorPoint(ccp(0.5,0.5))
    valueLabel:setPosition(self.tvWidth - 70,centerY)
    backSprie:addChild(valueLabel,2)

end

-- 自己的排名值、积分
function defenceEnemyRankSD:getSelfRankNum()
    local rankNum = 0
    local score = 0
	local uid = playerVoApi:getUid()
	if self.rankData then
		for k,v in pairs(self.rankData) do
            if v and playerVoApi:getPlayerName() == v[1] then
				rankNum = k
                score = v[2] or 0
                do break end
			end
		end
	end
	return rankNum, score
end

-- 个人数据统计 返回这些文字所占的总高度
function defenceEnemyRankSD:initTopContent()
    local lbY = self.bgSize.height - 60
    local lbX = 50
    local lbX1 = 290
    local lbInterval = 15
    local lbWidth = 230
    -- local myTotalScore = defenceEnemyVoApi:getPScore() -- 我的总积分值
    local myTotalScore = self.mdata[1] or 0 -- 我的总积分值
    local myHelpScore = self.mdata[4] or 0 -- 我的协防分数
    local myBattleScore = self.mdata[3] or 0  -- 我的防守分数
    local winRound = self.mdata[2] or 0  -- 个人胜利轮数
    local loseRate = defenceEnemyVoApi:getTotalLoseRate() -- 损失率
    local fontSize = G_getLS(20, 16)
    local lbColor = G_ColorBlue

    -- 我的总分数
    local totalScoreLb = G_addWrapLb(self.bgLayer, ccp(lbX, lbY), getlocal("rebelReactor_lb55", {myTotalScore}), fontSize, lbWidth, {anchorCcp=ccp(0,1), childNum=1, fColor=lbColor})
    lbY = lbY - (G_getH(totalScoreLb) + lbInterval)

    -- 胜利次数
    local maxRoundNum = defenceEnemyVoApi:getMaxRoundNum()

    local winRoundLb = G_addWrapLb(self.bgLayer, ccp(lbX, lbY), getlocal("rebelReactor_lb58", {winRound, maxRoundNum}), fontSize, lbWidth, {anchorCcp=ccp(0,1), childNum=1, fColor=lbColor})
    
    -- 损失率
    local loseRateLb = G_addWrapLb(self.bgLayer, ccp(lbX1, lbY), getlocal("rebelReactor_lb59", {G_keepNumber(loseRate * 100, 2)}), fontSize, lbWidth, {anchorCcp=ccp(0,1), childNum=1, fColor=lbColor})
    lbY = lbY - (G_getH(loseRateLb) + lbInterval)

    -- 我的防守分数
    local myBattleScoreLb = G_addWrapLb(self.bgLayer, ccp(lbX, lbY), getlocal("rebelReactor_lb57", {myBattleScore}), fontSize, lbWidth, {anchorCcp=ccp(0,1), childNum=1, fColor=lbColor})

    -- 我的协防分数
    local myHelpScoreLb = G_addWrapLb(self.bgLayer, ccp(lbX1, lbY), getlocal("rebelReactor_lb56", {myHelpScore}), fontSize, lbWidth, {anchorCcp=ccp(0,1), childNum=1, fColor=lbColor})
    lbY = lbY - (G_getH(myHelpScoreLb) + lbInterval)

    return lbY
end

function defenceEnemyRankSD:dispose()

    self.layerNum = nil
    self.tv = nil
    self.rankData = nil
    self.tvWidth = nil
    self.cellH = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end