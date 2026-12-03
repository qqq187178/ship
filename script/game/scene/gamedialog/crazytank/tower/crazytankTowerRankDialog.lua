--[[
	排行 --数据没改过来呢
]]

local crazytankTowerRankDialog = class("crazytankTowerRankDialog", smallDialog:new() )

function crazytankTowerRankDialog:dispose()
    eventDispatcher:removeEventListener("crazytank.tower.rank.close", self.closeListener)
    self.closeListener = nil

    crazytankVoApi:removeShowedDialog(self)
	self = nil
end

function crazytankTowerRankDialog:ctor(layerNum)
	crazytankVoApi:addShowedDialog(self)

    self.layerNum = layerNum
    self.isUseAmi = true

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local sd_w, sd_h = 546, 670
    local namefont, smallfont = G_getLS(22, 20), G_getLS(18, 16)

    self.bgSize = CCSizeMake(sd_w, sd_h)
    local titleCfg = {getlocal("mainRank") }
    self.bgLayer, self.titleLb = G_CreateCrazytank_SmallDialog1(CCSizeMake(sd_w, sd_h), titleCfg, handler(self, self.close) , self.layerNum,{addBlackBg = true})
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1),
                        CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0, layerNum = self.layerNum, touchNum = 9, anchorCcp = ccp(0.5, 0),callFun=handler(self, self.close)})

    G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1),
                        CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0,layerNum = self.layerNum, touchNum = 9, anchorCcp = ccp(0.5, 1),callFun=handler(self, self.close)})

    local tvWidth, tvHeight, cellHeight = 540, 470, 95
    self.rankList = crazytankVoApi:getTowerRankList()
    self.rankNum = #self.rankList
    self.cellNum = self.rankNum

    self.rankEmptyLb = G_addWrapLb2(self.bgLayer, ccp(sd_w * 0.5, sd_h - 74 - tvHeight * 0.5), getlocal("crazytank_ranknull"), G_getLS(22, 20), 500, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorGray2, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    if self.rankNum > 0 then
        self.rankEmptyLb:setVisible(false)
    else
        self.rankEmptyLb:setVisible(true)
    end

    local function refreshRankList()
        self.rankList = crazytankVoApi:getTowerRankList()
        self.rankNum = #self.rankList
        self.cellNum = self.rankNum

        if self.rankNum > 0 then
            self.rankEmptyLb:setVisible(false)
        else
            self.rankEmptyLb:setVisible(true)
        end
        if self.rankTv then
            local recordPoint = self.rankTv:getRecordPoint()
            self.rankTv:reloadData()
            self.rankTv:recoverToRecordPoint(recordPoint)
        end
    end
    local myrank = "-"
    local myuid = playerVoApi:getUid()
    self.rankTv = G_createTableView(CCSizeMake(tvWidth, tvHeight), self.cellNum, function ()
        return CCSizeMake(tvWidth, cellHeight)
    end, function (cell, cellSize, idx, cellNum)
        local itemBg = nil
        local rankIdx = idx + 1

         -- uid  关卡数  等级  名字  title 头像 头像框
        local player = self.rankList[rankIdx]
       

        if rankIdx <= 3 then
            itemBg = G_addSp3(cell, ccp(tvWidth * 0.5, cellHeight), string.format("crazytank_rankcell_bg%d.png", rankIdx), {anchorCcp = Anchor.UpperCenter})
            G_addSp3(itemBg, ccp(50, G_getH(itemBg) * 0.5), string.format("acHczb_rank%d.png", rankIdx), {anchorCcp = Anchor.MiddleCenter})
        else
            itemBg = G_addSp3(cell, ccp(tvWidth * 0.5, cellHeight), "crazytank_rankcell_bg4.png", {anchorCcp = Anchor.UpperCenter})
            local rankBg = G_addSp3(itemBg, ccp(50, G_getH(itemBg) * 0.5), "crazytank_new_rankbg.png", {anchorCcp = Anchor.MiddleCenter})
            G_addLb(rankBg, getCenterPoint(rankBg), (idx + 1), 20, {anchorCcp = Anchor.MiddleCenter})
        end

        local uid = player[1]
        local layerNum = player[2] or 0 --关卡数
        local level = player[3] or 1 --等级 
        local name = player[4] or " " --名字
        local headPic = player[6] or headCfg.default --头像
        local headFramePic = player[7] or headFrameCfg.default --头像框

        local photoSp = crazytankVoApi:createPlayerHead(headPic, headFramePic, nil, function() 

            crazytankVoApi:showPlayerDetail(1, {uid = uid, name = name, pic = headPic, bpic = headFramePic}, self.layerNum + 1)

        end)
        photoSp:setScale(65 / G_getW(photoSp))
        photoSp:setAnchorPoint(ccp(0.5, 0.5))
        photoSp:setPosition(ccp(150, G_getH(itemBg) * 0.5))
        photoSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        itemBg:addChild(photoSp)

        local playerNameLb = G_addWrapLb2(itemBg, ccp(218, G_getH(itemBg) - 26), name, G_getLS(20, 18), 160, {anchorCcp = Anchor.MiddleLeft, bold = true})
        local lvLb = G_addWrapLb2(itemBg, ccp(218, G_getH(itemBg) - 60), getlocal("fightLevel", {level} ), G_getLS(20, 18), 160, {anchorCcp = Anchor.MiddleLeft, bold = true})
        
        local layerLb = G_addLb(itemBg, ccp(G_getW(itemBg) - 110, G_getH(itemBg) * 0.5), getlocal("crazytank_tower_rank_layer", {layerNum}), 20, {anchorCcp = Anchor.MiddleLeft})


        if myuid == uid then
            myrank = rankIdx
        end
    end)
    self.rankTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.rankTv:setPosition((sd_w - tvWidth) * 0.5, sd_h - 57 - tvHeight)
    self.rankTv:setMaxDisToBottomOrTop(0)
    self.bgLayer:addChild(self.rankTv, 2)


    local myrankBg = G_addSp3(self.bgLayer, ccp(sd_w * 0.5,  G_getPy(self.rankTv) - 5 ), "crazytank_rankcell_bg5.png", {anchorCcp = ccp(0.5, 1)})
    local rankIdxBg = G_addSp3(myrankBg, ccp(52, G_getH(myrankBg) * 0.5), "crazytank_rankidxbg.png", {anchorCcp = Anchor.MiddleCenter})
    local myrankLb = G_addLb(rankIdxBg, getCenterPoint(rankIdxBg), myrank, 20, {anchorCcp = Anchor.MiddleCenter})

    local photoSp = crazytankVoApi:createPlayerHead(crazytankVoApi:getHead(), crazytankVoApi:getHfid(), nil, function() end)
    photoSp:setScale(65 / G_getW(photoSp))
    photoSp:setAnchorPoint(ccp(0.5, 0.5))
    photoSp:setPosition(ccp(150, G_getH(myrankBg) * 0.5))
    photoSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    myrankBg:addChild(photoSp)

    local playerNameLb = G_addWrapLb2(myrankBg, ccp(218, G_getH(myrankBg) * 0.5 + 7 ), playerVoApi:getPlayerName(), G_getLS(20, 18), 160, { lbType = "left",  anchorCcp = ccp(0, 0), bold = true})
    --等级
    local vo = crazytankVoApi:getVo()
    local level = vo.level or 0 --等级
    local layerNum = crazytankVoApi:getTowerPassMax()
    local lvLb = G_addWrapLb2(myrankBg, ccp(218, G_getH(myrankBg) * 0.5 - 7  ), getlocal("fightLevel", {level}), G_getLS(20, 18), 160, {lbType = "left", anchorCcp = ccp(0, 1), bold = true})
    
    local layerLb = G_addLb(myrankBg, ccp(G_getW(myrankBg) - 110, G_getH(myrankBg) * 0.5), getlocal("crazytank_tower_rank_layer", {layerNum}) , 20, {anchorCcp = ccp(0, 0.5)})

    sceneGame:addChild(self.dialogLayer, self.layerNum)


    self.closeListener = function (event, data)
        self:close()
    end
    eventDispatcher:addEventListener("crazytank.tower.rank.close", self.closeListener)     
end

return crazytankTowerRankDialog