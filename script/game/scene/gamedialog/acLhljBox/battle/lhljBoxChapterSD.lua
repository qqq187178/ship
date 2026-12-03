lhljBoxChapterSD=newSmallDialog:new()

function lhljBoxChapterSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    nc.noTouchBg = true
	return nc
end

function lhljBoxChapterSD:initOtherParams(params)
   
end

function lhljBoxChapterSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end
    local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(G_SW,G_SH), {opacity = 0,layerNum = self.layerNum, anchorCcp = ccp(0,0)})
    
    self:initChapterNode()
end

function lhljBoxChapterSD:initChapterNode()

    if self.bg and self.bg:getParent() then
        self.bg:removeFromParentAndCleanup(true)
        self.bg = nil
    end

    local mw,mh = 483,661

    local bg = G_addSp_noPlist(self.bgLayer, "public/acLhlj/ac_lhlj_chapter_bg.png", ccp(G_SW /2,G_SH - 224), {layerNum = self.layerNum, anchorCcp=ccp(0.5,1)})
    self.bg = bg

    local closeFunc = function()
        self:close()
    end

    G_addSp(bg,ccp(mw - 14,G_getH(bg) - 8),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})

    self.vo = acLhljBoxVoApi:getVo()

    local cfg = acLhljBoxVoApi:getCfg()

    local isCheckpointMax, isChapterMax = false, false
    local checkpointMax, chatperMax = #cfg.levelPve, #cfg.levelPvechapter

    local checkpointId, rewarded_chapterId = (self.vo.adventure[1] or 1), (self.vo.adventure[2] or 0)
    if checkpointId > checkpointMax then
        checkpointId = checkpointMax
        isCheckpointMax = true
    end
    if rewarded_chapterId >= chatperMax then
        rewarded_chapterId = chatperMax - 1
        isChapterMax = true
    end
    local checkpointCfg = cfg.levelPve[checkpointId]
    local chapter = Split(checkpointCfg.level, ",")
    local chapterId, subchapterId = tonumber(chapter[1]), tonumber(chapter[2])
    local rewardchapterCfg = cfg.levelPvechapter[rewarded_chapterId + 1]
    local rewardchapter = Split(cfg.levelPve[rewardchapterCfg.level].level, ",")
    local rewardchapterId, rewardsubchapterId = tonumber(rewardchapter[1]), tonumber(rewardchapter[2])

    --顶部奖励
    local topFloor = G_addScale9Sp(self.bg, ccp(mw / 2,mh - 47), "lhlj_battle_rd_sc9.png", CCRect(40,40, 1, 1), CCSizeMake(445,148), {anchorCcp = ccp(0.5,1)})
    local sp_zjjl =  G_addSp(topFloor,ccp(7,G_getH(topFloor) - 3),"lhlj_battle_zjjl_f.png",{anchorCcp=ccp(0,1)})
    G_addWrapLb(sp_zjjl,ccp(G_getW(sp_zjjl) / 2 - 7,G_getH(sp_zjjl) / 2),getlocal("crazytank_chapterreward"),G_getLS(16,14),G_getW(sp_zjjl), {anchorCcp=ccp(0.5,0.5), lbType="center"})

    local chapter_lb = G_addWrapLb(topFloor,ccp(G_getW(topFloor) - 20,G_getH(topFloor) - 24),getlocal("ac_lhlj_chapter_desc",{4,20}),G_getLS(16,16),G_getW(topFloor) - 140, {fColor = ccc3(37,57,64),anchorCcp=ccp(1,0.5), lbType="right"})
    
    local chatperRewardTip = ""
    if isChapterMax then
        chatperRewardTip = getlocal("crazytank_chaperallrewarded")
    else
        chatperRewardTip = getlocal("crazytank_chapterrewardcon", {rewardchapterId, rewardsubchapterId})
    end
    chapter_lb:setString(chatperRewardTip)

    local able = false
    if chapterId > rewardchapterId then
        able = true
    end
    if isCheckpointMax and rewardchapterId >= chatperMax then
        if chapterId >= rewardchapterId then
            able = true
        end
    end
    if (not isChapterMax) and able then
        local rewardFunc = function()
            acLhljBoxVoApi:sockRequest("battle.advreward", {}, function (data)
                if data.reward then
                    G_takeReward(FormatItem(data.reward), data, true)
                end
                self:initChapterNode()
                eventDispatcher:dispatchEvent("LhljBox.message",{type = "box.speed"}) --复用type 功能是刷新宝箱数量
            end)
        end
        local up_btn = G_addSp(topFloor,ccp(G_getW(topFloor) - 25,G_getH(topFloor) / 2 - 8),"ac_lhlj_btn_yellow_small.png",{callFun = rewardFunc,layerNum =self.layerNum,anchorCcp=ccp(1,0.5)})
        local up_title = G_addWrapLb(up_btn,getCenterPoint(up_btn),getlocal("daily_scene_get"),G_getLS(18,16),140, {fColor = ccc3(52,39,24),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
    end

    self:createRewardList(topFloor,rewardchapterCfg.re,65) --checkpointCfg.re

    --banner
    local banner = G_addSp(self.bg,ccp(mw / 2,mh - 198),"lhlj_battle_gk_banner.png",{anchorCcp=ccp(0.5,1)})
    local epic = acLhljBoxVoApi:getShipInfoPic(checkpointCfg.view[1])
    local eqIcon = G_addSp(banner,ccp(G_getW(banner) / 2,G_getH(banner) / 2),epic,{anchorCcp = ccp(0.5,0.5)})
    local gk_f = G_addSp(banner,ccp(G_getW(banner) / 2,G_getH(banner) - 6),"lhlj_battle_gk_f.png",{anchorCcp=ccp(0.5,1)})
    local gk_lb = G_addWrapLb(gk_f,ccp(G_getW(gk_f) / 2,G_getH(gk_f) / 2),getlocal("ac_lhlj_chapter_title",{chapterId, subchapterId}),G_getLS(16,16),G_getW(gk_f), {anchorCcp=ccp(0.5,0.5), lbType="center"})

    --底部奖励
    local downFloor = G_addScale9Sp(self.bg, ccp(mw / 2,mh - 396), "lhlj_battle_rd_sc9.png", CCRect(40,40, 1, 1), CCSizeMake(445,148), {layerNum = self.layerNum, anchorCcp = ccp(0.5,1)})
    local sp_tgjl =  G_addSp(downFloor,ccp(7,G_getH(downFloor) - 3),"lhlj_battle_tgkl_f.png",{anchorCcp=ccp(0,1)})
    G_addWrapLb(sp_tgjl,ccp(G_getW(sp_tgjl) / 2 - 7,G_getH(sp_tgjl) / 2),getlocal("activity_yxclt_award_title2"),G_getLS(16,14),G_getW(sp_tgjl), {anchorCcp=ccp(0.5,0.5), lbType="center"})
    
    self:createRewardList(downFloor,checkpointCfg.re)

    --攻击按钮
    local okFunc = function()
        if isCheckpointMax then
            G_showTipsDialog(getlocal("crazytank_checkpointall"))
            do return end
        end
        acLhljBoxVoApi:sockRequest("battle.adventure", {}, function (data)
            data.btype = 1
            local battleScene = G_requireLua("game/scene/gamedialog/acLhljBox/battle/lhljBoxBattleScene")
            battleScene:getInstance():init(data, self.layerNum + 1)
            self:initChapterNode()

            local checkpointId = acLhljBoxVoApi:getCheckPointPassedLv() -- 当前通关数
            local needPassId = acLhljBoxVoApi:getShowHelpLv() -- 需要通关的等级
            if checkpointId == needPassId then
                eventDispatcher:dispatchEvent("checkPoint.help", {type = "checkPoint.help"})
            end
            eventDispatcher:dispatchEvent("LhljBox.message",{type = "box.speed"}) --复用type 功能是刷新宝箱数量
        end)
    end
    -- local attack_btn = G_addSp(self.bg,ccp(mw / 2,37),"ac_lhlj_btn_blue.png",{callFun = okFunc,layerNum =self.layerNum,anchorCcp=ccp(0.5,0)})
    
    local attack_btn = G_addBtn(self.bg, self.layerNum, ccp(mw / 2,37), "", "ac_lhlj_btn_blue.png", "ac_lhlj_btn_blue.png", okFunc, {anchorCcp=ccp(0.5, 0)})
    local attack_lb = G_addWrapLb(attack_btn,getCenterPoint(attack_btn),getlocal("tankAtk"),G_getLS(22,20),190, {fColor = ccc3(52,39,24),anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
    
    if isCheckpointMax then
        attack_btn:setEnabled(false)
    end
end

function lhljBoxChapterSD:createRewardList(parent,reward,itemW)
    local midW1 = 8
    local itemW1 = itemW or 75
    local pos = 18 + itemW1 / 2
    local rd = FormatItem(reward,nil,true)
    local num  = SizeOfTable(rd)
    local posXTb = G_getIconSequencePosx(1,itemW1 + midW1,pos,num)
    -- local cfg = {lhlj={{p2=1,index=1},{p2=1,index=2},{p2=1,index=3},{p2=1,index=4},{p2=1,index=5}}}
    for k,v in pairs(rd) do
        G_addItem(parent,self.layerNum + 1,ccp(posXTb[k],25 + itemW1 / 2),itemW1,v,{anchorCcp = ccp(0.5,0.5),islhlj=true})
    end
end


function lhljBoxChapterSD:dispose()
    G_rj("public/acLhlj/ac_lhlj_chapter_bg.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




