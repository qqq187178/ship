
-- 联合利剑 竞技场排行榜奖励领取弹板
acLhljBoxArenaRankRewardGetSD=newSmallDialog:new()

function acLhljBoxArenaRankRewardGetSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acLhljBoxArenaRankRewardGetSD:disposeOther()
    G_rj("public/acLhlj/ac_lhlj_chge_eqip_bg1.png")
end

function acLhljBoxArenaRankRewardGetSD:initOtherParams(params)
    if params.rankType then
        self.rankType = params.rankType
    end
    if params.callBack then
        self.callback = params.callBack
    end
end

function acLhljBoxArenaRankRewardGetSD:initContent()
    
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    -- 底图
    local bg = G_addSp_noPlist(self.bgLayer, "public/acLhlj/ac_lhlj_chge_eqip_bg1.png", ccp(G_SW /2,G_SH/2), {anchorCcp=ccp(0.5,0.5)})
    local bgW, bgH = G_getW(bg), G_getH(bg)
    self.bgW = bgW
    self.bgH = bgH
    self.panelBg = bg

    -- 标题、关闭按钮
    local titleBg = G_addSp(bg,ccp(bgW/2,G_getH(bg) + 22),"ac_lhlj_detail_tbg.png",{anchorCcp=ccp(0.5,1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("crazytank_rankreward_confirm"),G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    local closeFunc = function()
        self:close()
    end

    G_addSp(titleBg,ccp(G_getW(titleBg) - 14,G_getH(titleBg) - 4),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})
   
    -- 奖励展示部分
    self.cfg = acLhljBoxVoApi:getCfg()

    local _, weekrank, dayrank = acLhljBoxVoApi:getMyRankInfo()
    local rank, rankRewardCfg = 0, {}
    if self.rankType == 1 then
        rank = dayrank
        rankRewardCfg = self.cfg.dfsp1
    elseif self.rankType == 2 then
        rank = weekrank
        rankRewardCfg = self.cfg.dfsp2
    end

    local reward = {}
    for k, v in pairs(rankRewardCfg) do
        if not v.rank[2] then
            if v.rank[1] == rank then
                reward = v.re
                do break end
            end
        else
            if rank >= v.rank[1] and rank <= v.rank[2] then
                reward = v.re
                do break end
            end
        end
    end
    local rankNoticeLb = G_addWrapLb(self.panelBg, ccp(bgW * 0.5, bgH - 100), getlocal(string.format("crazytank_rankreward_notice%d", self.rankType), {rank}), G_getLS(22, 18), bgW - 60, {anchorCcp = ccp(0.5, 1), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop, fColor = ccc3(37,57,64)})

    local rewardList = FormatItem(reward)
    local rnum = #rewardList
    local rIconWidth, rIconSpace = 75, 10
    local sx = G_getCenterSx(bgW, rIconWidth, rnum, rIconSpace)
    local sy = rankNoticeLb:getPositionY() - G_getH(rankNoticeLb) - 70

    for k, v in pairs(rewardList) do
        G_addItem(self.panelBg,self.layerNum,ccp(sx + (k - 1) * (rIconWidth + rIconSpace), sy),rIconWidth,v,{anchorCcp=ccp(0.5,0.5), touchNum=2, islhlj=true})
    end

    -- 领奖按钮
    local btnY = 70
    local function getFunc()
        if G_checkClickEnable() == false then
            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)

        local cmd = "karena.rankreward"
        acLhljBoxVoApi:sockRequest(cmd, {method = self.rankType}, function (data)
            if data.reward then
                local rewardList = FormatItem(data.reward)
                G_takeReward(rewardList, nil, true)
            end

            eventDispatcher:dispatchEvent("shipFormation.ChangeGem", {type = "changeProp"})

            acLhljBoxVoApi:setMyRankInfo(self.rankType, 0)
            
            if self.callback and type(self.callback) == "function" then
                self.callback()
            end

            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

        end)

        self:close()
    end
    local btnStr = getlocal("daily_scene_get")
    local btnPic = "ac_lhlj_btn_blue.png"
    local btnGet = G_addBtn(self.panelBg, self.layerNum, ccp(self.bgW/2, btnY), btnStr, btnPic, btnPic, getFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4, scale=0.9, fsize=G_getLS(20, 18)/0.9, lbTag=111})
    local btnLb = tolua.cast(btnGet:getChildByTag(111),"CCLabelTTF")
    if btnLb then
        btnLb:setColor(ccc3(51, 51, 51))
    end
end