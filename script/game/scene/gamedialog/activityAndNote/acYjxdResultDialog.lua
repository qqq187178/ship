-- --营救行动   战斗结果 展示（已用）
acYjxdResultDialog = commonDialog:new()

function acYjxdResultDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil 
    G_ap("public/acYjxd/acYjxdPlist2")
    return nc
end 

function acYjxdResultDialog:initTableView()
    self:initTitle()
end

function acYjxdResultDialog:setData(result) --1 是胜利 2是失败
    self.resultKey = result
end

function acYjxdResultDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    -- 需要传递参数 胜利还是失败
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg

    local bgstr = "public/acYjxd/ac_yjxd_other_bg.jpg"
    if self.resultKey == 1 then
        bgstr = "public/acYjxd/ac_yjxd_win_bg.jpg"
    else
        bgstr = "public/acYjxd/ac_yjxd_lose_bg.jpg"
    end
    --背景
    local bkg = G_addSp_noPlist(self.bgLayer, bgstr, ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=2})
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height
    -- -- 活动时间
    if self.resultKey == 1 then
         --底部背景
         local bottombg = G_addSp(bkg, ccp(G_VisibleSizeWidth*0.5, 80), "ac_yjxd_result_win.png", {anchorCcp=ccp(0.5,0)})
         -- 添加我的阵营按钮
         local function showTroopsCallback()
             require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdShowTroopDialog"
             local td = acYjxdShowTroopDialog:new()
             local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_yjxd_mytroops"), true, self.layerNum+1);
             sceneGame:addChild(dialog, self.layerNum + 1)
         end
         local mytroopsbtn = G_addBtn(bottombg, self.layerNum, ccp(570, G_isIPad(350,200)), "", "ac_yjxd_my_troops.png", "ac_yjxd_my_troops.png", showTroopsCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})
 
         --添加两条背景描述
         local titlebg1 = G_addSp(bkg, ccp(G_VisibleSizeWidth*0.5 - 650, bkg:getContentSize().height - 150), "ac_yjxd_result_winlbbg.png", {anchorCcp=ccp(0.5,0.5)})
         local title1 = G_addWrapLb(titlebg1, ccp(titlebg1:getContentSize().width/2, titlebg1:getContentSize().height/2), getlocal("ac_yjxd_battle_win_des1"), G_getLS(35,24), titlebg1:getContentSize().width, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
         local titlebg2 = G_addSp(bkg, ccp(G_VisibleSizeWidth*0.5 - 650, bkg:getContentSize().height - 250), "ac_yjxd_result_winlbbg.png", {anchorCcp=ccp(0.5,0.5)})
         local title2 = G_addWrapLb(titlebg2, ccp(titlebg1:getContentSize().width/2, titlebg1:getContentSize().height/2), getlocal("ac_yjxd_battle_win_des2"), G_getLS(35,24), titlebg1:getContentSize().width, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
         local function btnCallback()
             self:close()
         end

         G_addBtn(bottombg, self.layerNum, ccp(G_VisibleSizeWidth*0.5, G_isIPad(230,80)), getlocal("ac_yjxd_result_btn_2"), "ac_yjxd_btn_blue.png", "ac_yjxd_btn_blue.png", btnCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})
        
         G_addOneEff(bkg, ccp(G_VisibleSizeWidth*0.5, bkg:getContentSize().height - 200), 15, "ac_yjxd_sl_", {startIdx = 1,isOne = true, delay = 0.03, scale = 2, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
         local moveTo=CCMoveTo:create(0.24,CCPointMake(G_VisibleSizeWidth*0.5 - 50, bkg:getContentSize().height - 150))
         titlebg1:runAction(moveTo)
 
         local CCDelayTime = CCDelayTime:create(0.24)
         local moveTo2 = CCMoveTo:create(0.24,CCPointMake(G_VisibleSizeWidth*0.5 + 50, bkg:getContentSize().height - 250))
         local acArr=CCArray:create()
         acArr:addObject(CCDelayTime)
         acArr:addObject(moveTo2)
         local seq=CCSequence:create(acArr)
         titlebg2:runAction(seq)

         bottombg:setOpacity(0)
 
    elseif  self.resultKey == 2 then
        --底部背景
        local bottombg = G_addSp(bkg, ccp(G_VisibleSizeWidth*0.5, 80), "ac_yjxd_result_lose.png", {anchorCcp=ccp(0.5,0)})
        -- 添加我的阵营按钮
        local function showTroopsCallback()
            require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdShowTroopDialog"
            local td = acYjxdShowTroopDialog:new()
            local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_yjxd_mytroops"), true, self.layerNum+1);
            sceneGame:addChild(dialog, self.layerNum + 1)
        end
        local mytroopsbtn = G_addBtn(bottombg, self.layerNum, ccp(570, G_isIPad(350,200)), "", "ac_yjxd_my_troops.png", "ac_yjxd_my_troops.png", showTroopsCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})
        -- G_addWrapLb(bottombg, ccp(50, 150), getlocal("ac_yjxd_battle_kill_soliders",{}), G_getLS(24,20), 500, {anchorCcp=ccp(0, 1), lbType="left"})
        -- G_addWrapLb(bottombg, ccp(50, 100), getlocal("ac_yjxd_battle_get_score",{0}), G_getLS(24,20), 500, {anchorCcp=ccp(0, 1), lbType="left"})
        --添加两条背景描述
        local titlebg1 = G_addSp(bkg, ccp(G_VisibleSizeWidth*0.5 - 700, bkg:getContentSize().height - 160), "ac_yjxd_result_loselbbg.png", {anchorCcp=ccp(0.5,0.5)})
        local title1 = G_addWrapLb(titlebg1, ccp(titlebg1:getContentSize().width/2, titlebg1:getContentSize().height/2), getlocal("ac_yjxd_battle_lose_des1"), G_getLS(35,24), titlebg1:getContentSize().width, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        local titlebg2 = G_addSp(bkg, ccp(G_VisibleSizeWidth*0.5 -  600, bkg:getContentSize().height - 250), "ac_yjxd_result_loselbbg.png", {anchorCcp=ccp(0.5,0.5)})
        local title2 = G_addWrapLb(titlebg2, ccp(titlebg1:getContentSize().width/2, titlebg1:getContentSize().height/2), getlocal("ac_yjxd_battle_lose_des2"), G_getLS(35,24), titlebg1:getContentSize().width, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        local function btnCallback()
            self:close()
        end
        G_addBtn(bottombg, self.layerNum, ccp(G_VisibleSizeWidth*0.5, G_isIPad(230,80)), getlocal("ac_yjxd_result_btn_2"), "ac_yjxd_btn_yel.png", "ac_yjxd_btn_yel.png", btnCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})
        G_addOneEff(bkg, ccp(G_VisibleSizeWidth*0.5, bkg:getContentSize().height - 200), 15, "ac_yjxd_sb_", {startIdx = 1,isOne = true, delay = 0.03, scale = 2, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
        local moveTo=CCMoveTo:create(0.24,CCPointMake(G_VisibleSizeWidth*0.5 - 100, bkg:getContentSize().height - 160))
        titlebg1:runAction(moveTo)

        local CCDelayTime = CCDelayTime:create(0.24)
        local moveTo2 = CCMoveTo:create(0.24,CCPointMake(G_VisibleSizeWidth*0.5 + 100, bkg:getContentSize().height - 250))
        local acArr=CCArray:create()
        acArr:addObject(CCDelayTime)
        acArr:addObject(moveTo2)
        local seq=CCSequence:create(acArr)
        titlebg2:runAction(seq)
        bottombg:setOpacity(0)
    end
    

end

function acYjxdResultDialog:updateUI()
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
end

function acYjxdResultDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    G_rp("public/acYjxd/acYjxdPlist2")
    
end