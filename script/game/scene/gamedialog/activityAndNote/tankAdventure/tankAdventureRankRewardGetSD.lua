
-- 挂机玩法 排行榜奖励领取弹板
tankAdventureRankRewardGetSD=newSmallDialog:new()

function tankAdventureRankRewardGetSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/acLhlj/acLhljImage1")  
	return nc
end

function tankAdventureRankRewardGetSD:disposeOther()
    G_rp("public/acLhlj/acLhljImage1")  
    G_rj("public/acLhlj/ac_lhlj_chge_eqip_bg1.png")
end

function tankAdventureRankRewardGetSD:initOtherParams(params)
    if params.callBack then
        self.callback = params.callBack
    end
end

function tankAdventureRankRewardGetSD:initContent()
    
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)

    if self.titleLb then
        self.titleLb:setVisible(false)
    end

    local closeFunc = function()
        self:close()
    end

    local bg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 0), "tankAdventure_sdBg.png", CCRect(240, 25, 1, 1), CCSizeMake(self.dialogWidth, self.dialogHeight), {anchorCcp = ccp(0.5,0), childNum=0})
    local mw,mh = G_getW(bg), G_getH(bg)

    -- 标题、关闭按钮
    local titleBg = G_addScale9Sp(bg, ccp(mw/2+2,G_getH(bg) + 4), "ac_lhlj_detail_tbg.png", CCRect(110, 20, 2, 2), CCSizeMake(self.dialogWidth, 40), {anchorCcp=ccp(0.5, 1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg), self.titleStr,G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    local closeFunc = function()
        self:close()
    end

    G_addSp(titleBg,ccp(G_getW(titleBg) - 14,G_getH(titleBg) - 4),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})

    -- 奖励展示部分
    self.cfg = tankAdventureVoApi:getCfg()
    local rank = tankAdventureVoApi:getYRank()
    local rankRewardCfg = self.cfg.rankList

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
    local rankNoticeLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth * 0.5, self.dialogHeight-77), getlocal(string.format("crazytank_rankreward_notice%d", 1), {rank}), G_getLS(20, 18), self.dialogWidth - 40, {anchorCcp = ccp(0.5, 0.5), lbType="center", fColor = ccc3(37,57,64)})

    -- 奖励
    local rBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 240), "ac_lhlj_black_sc9.png", CCRect(5,5,1,1), CCSizeMake(446, 172), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local bgW = G_getW(rBg)
    local rewardList = FormatItem(reward)
    local rnum = #rewardList
    local rIconWidth, rIconSpace = 60, 5
    local sx = G_getCenterSx(bgW, rIconWidth, rnum, rIconSpace)
    local sy = G_getH(rBg)/2

    for k, v in pairs(rewardList) do
        G_addItem(rBg,self.layerNum,ccp(sx + (k - 1) * (rIconWidth + rIconSpace), sy),rIconWidth,v,{anchorCcp=ccp(0.5,0.5), touchNum=2, islhlj=true})
    end

    -- 领奖按钮
    local btnY = 65
    local function getFunc()
        if G_checkClickEnable() == false then
            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)

        local function getCallBack()
            if self.callback then
                self.callback()
            end
            self:close()
        end

        tankAdventureVoApi:getRankReward(getCallBack)
    end
    local btnStr = getlocal("daily_scene_get")
    local btnPic = "ac_lhlj_btn_blue.png"
    local btnGet = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, btnY), btnStr, btnPic, btnPic, getFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4, fsize=G_getLS(20, 18), lbTag=111})
    local btnLb = tolua.cast(btnGet:getChildByTag(111),"CCLabelTTF")
    if btnLb then
        btnLb:setColor(ccc3(51, 51, 51))
    end
end