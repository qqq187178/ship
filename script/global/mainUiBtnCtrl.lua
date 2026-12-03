-- 主界面按钮控制器
mainUiBtnCtrl = {
    btnW = 100,
    showStateTb = {} --当前展开状态，1展开，0收缩
}

function mainUiBtnCtrl:dispose()
    self.showBtnList = {}
    self.btnNode = nil
    self.showStateTb = {}
end

-- 展开还是收缩
function mainUiBtnCtrl:init(parent, layerNum)
    self.parent = parent
    self.layerNum = layerNum

    if self and self.btnNode then
        self.btnNode:removeFromParentAndCleanup(true)
        self.btnNode = nil
    end
    self.btnNode = CCNode:create()
    self.btnNode:setPosition(0, 0)
    parent:addChild(self.btnNode, 100)

    self.redSpList = {}
    self.showBtnList = {}

    -- 上方按钮配置，从上向下，从右向左
    local topBarCfg = {
        {
            {
                index = 1,
                name = "mainUI_btn_name_zl",
                icon = "ac_lhlj_order.png",
                clkFun = function()
                    acLhljBoxVoApi:sockRequest("get",{},function()
                        require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljCzlbSD"
                        local td = acLhljCzlbSD:new()
                        local initData = {
                            layerNum = layerNum + 1,
                            width = G_SW,
                            height = G_SH,
                            titleStr = "",
                            noTouch = true,
                            needRefresh = true,
                            dataTb = {}
                        }
                        td:init(initData)
                    end)
                end,
                redFun = function()
                    return acLhljBoxVoApi:canDraw_czlb()
                end,
                moveIdx = 1
            }, {
                index = 2,
                name = "mainUI_btn_name_other",
                icon = "ac_lhlj_055d.png",
                clkFun = function()
                    print("clk")
                    local acLhljBzdlVo = activityVoApi:getActivityVo("lhljBzdl")
                    if acLhljBzdlVo == nil or activityVoApi:isStart(acLhljBzdlVo) == false then
                        smallDialog:showTipsDialog("PanelPopup.png",
                                                   CCSizeMake(500, 400),
                                                   CCRect(0, 0, 400, 350),
                                                   CCRect(168, 86, 10, 10),
                                                   getlocal("acOver"), 28)
                        self:refreshBtnList()
                        do
                            return
                        end
                    end
                    acLhljBzdlVoApi:showDialog(layerNum + 1)
                end,
                showFun = function()
                    local lhljBzdlVo = activityVoApi:getActivityVo("lhljBzdl")
                    return lhljBzdlVo and activityVoApi:isStart(lhljBzdlVo) or false
                end,
                moveIdx = 1
            }, {
                index = 1,
                name = "mainUI_btn_name_trade",
                icon = "ac_lhlj_tradeWar.png",
                clkFun = function()
                    acLhljBoxVoApi:showHelpSD(layerNum + 1)
                end,
                showFun = function()
                    local vo = acLhljBoxVoApi:getVo()

                    local checkpointId = acLhljBoxVoApi:getCheckPointPassedLv() -- 当前通关数
                    local needPassId = acLhljBoxVoApi:getShowHelpLv() -- 需要通关的等级
                    return checkpointId < needPassId
                end,
                moveIdx = 1
            }
        }
    }
    -- 下方按钮配置，从下向上，从右向左
    local bottomBarCfg = {
        {
            -- 第1行
            {
                index = 1,
                name = "mainUI_btn_name_xy",
                icon = "ac_lhlj_btn_xh.png",
                clkFun = function()
                    print("clk")
                    self:moveBtnEff(2)
                end,
                showFun = function()
                    return acLhljBoxVoApi:isFuncOpen(3) or acLhljBoxVoApi:isFuncOpen(4)
                end
            }, {
                index = 2,
                name = "mainUI_btn_name_hdl",
                icon = "ac_lhlj_btn_hdl.png",
                tag = 3333,
                clkFun = function()
                    print("clk")
                    -- boss
                    if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and crazyTankGuideMgr.curStep==345)then
                        crazyTankGuideMgr:toNextStep()
                    end
                    acLhljBoxVoApi:showBossSD(self.layerNum)
                end,
                moveIdx = 2,
                showFun = function()
                    local able = acLhljBoxVoApi:isFuncOpen(4)
                    return able or false
                end
            }, {
                index = 3,
                name = "mainUI_btn_name_zyz",
                icon = "ac_lhlj_pvp_elo.png",
                tag = 2222,
                clkFun = function()
                    print("clk")
                    -- 关卡
                    if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and crazyTankGuideMgr.curStep==344)then
                        crazyTankGuideMgr:toNextStep()
                    end
                    acLhljBoxVoApi:showChapterSD(self.layerNum)
                end,
                moveIdx = 2,
                showFun = function()
                    local able = acLhljBoxVoApi:isFuncOpen(3)
                    return able or false
                end
            }
        }, {
            -- 第2行
            {
                index = 1,
                name = "mainUI_btn_name_jsyx",
                icon = "ac_lhlj_pvp2.png",
                tag = 1111,
                clkFun = function()
                    if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and crazyTankGuideMgr.curStep==346)then
                        crazyTankGuideMgr:toNextStep()
                    end
                    acLhljBoxVoApi:showPvpRankSD(layerNum + 1)
                end,
                showFun = function()
                    local able = acLhljBoxVoApi:isFuncOpen(9)
                    return able or false
                end,
            }
        }, {
            -- 第3行
            {
                index = 1,
                name = "mainUI_btn_name_rw",
                icon = "ac_lhlj_btn_wf.png",
                clkFun = function()
                    print("clk")
                    acLhljBoxVoApi:showTaskSD(self.layerNum)
                end,
                showFun = function()
                    local able = acLhljBoxVoApi:isFuncOpen(7)
                    return able or false
                end,
            }
        }
    }

    local function removeBtn(cfg)
        local len1 = #cfg
        for i = len1, 1, -1 do
            local len2 = #cfg[i]
            for j = len2, 1, -1 do
                if cfg[i][j].showFun and cfg[i][j].showFun() ~= true then
                    table.remove(cfg[i], j)
                end
            end
        end
    end
    removeBtn(topBarCfg)
    removeBtn(bottomBarCfg)

    local function addBtn(cfg, isTop)
        for k1, v1 in pairs(cfg) do
            local addX = 0
            local sy = G_SH - 100 - (k1 - 1) * 120
            if isTop == false then
                sy = 80 + (k1 - 1) * 120
            elseif k1 == 1 then
                -- 添加伸缩按钮
                addX = 50
                self:addArrowBtn(self.btnNode, sy)
            end
            for k2, v2 in pairs(v1) do
                local sx = G_SW - 60 - (k2 - 1) * self.btnW - addX
                local btn = G_addSp(self.btnNode, ccp(sx, sy), v2.icon, {
                    anchorCcp = ccp(0.5, 0.5),
                    touchNum = 3,
                    layerNum = layerNum,
                    callFun = v2.clkFun,
                    tag = v2.tag
                })
                if v2.name and v2.name ~= "" then
                    G_addSp(btn, ccp(G_getW(btn) * 0.5, 0), "ac_lhlj_tx_f.png",
                            {
                        anchorCcp = ccp(0.5, 0.5),
                        tag = 1100
                    })
                    G_addWrapLb(btn, ccp(G_getW(btn) * 0.5, 0),
                                getlocal(v2.name), G_getLS(20, 18), self.btnW, {
                        anchorCcp = ccp(0.5, 0.5),
                        lbType = "center",
                        tag = 1101
                    })
                    if v2.redFun then
                        local redSp = G_addSp(btn, ccp(G_getW(btn)-20, G_getH(btn)-20), "newNumBg.png", {
                            anchorCcp = ccp(0.5, 0.5),
                            tag = 1102
                        })
                        redSp:setVisible(false)

                        table.insert(self.redSpList, {redSp = redSp, redFun = v2.redFun})
                    end
                end
                if v2.moveIdx then
                    if self.showBtnList[v2.moveIdx] == nil then
                        self.showBtnList[v2.moveIdx] = {}
                    end
                    table.insert(self.showBtnList[v2.moveIdx], btn)
                    self.showStateTb[v2.moveIdx] = self.showStateTb[v2.moveIdx] or 1
                    if self.showStateTb[v2.moveIdx]==0 then
                        btn:setVisible(false)
                        btn:setAnchorPoint(ccp(999, 0.5))
                    end
                end
            end
        end
    end

    addBtn(topBarCfg, true)
    addBtn(bottomBarCfg, false)

    return self.btnNode
end

function mainUiBtnCtrl:moveBtnEff(moveIdx, effTime)
    local effTime = effTime or 0.5
    if effTime>0 then
        self.showStateTb[moveIdx] = self.showStateTb[moveIdx]==1 and 0 or 1
    end
    for idx, btn in pairs(self.showBtnList[moveIdx]) do
        local isShow = btn:isVisible()
        local sx = G_getPx(btn)
        local sy = G_getPy(btn)
        if btn:isVisible() == true then
            E_moveTo(btn, ccp(sx + self.btnW * (idx - 1), sy), effTime)
            E_fadeOut(btn, effTime, function()
                btn:setVisible(false)
                btn:setPosition(sx, sy)
                btn:setAnchorPoint(ccp(999,0.5))
            end)
            local lb = tolua.cast(btn:getChildByTag(1101), "CCLabelTTF")
            E_fadeOut(lb, effTime)
            local redSp = tolua.cast(btn:getChildByTag(1102), "CCSprite")
            if redSp then
                E_fadeOut(redSp, effTime)
            end
            local sp = tolua.cast(btn:getChildByTag(1100), "CCSprite")
            E_fadeOut(sp, effTime)
            self.arrowBtn:setFlipX(false)
        else
            btn:setAnchorPoint(ccp(0.5,0.5))
            btn:setVisible(true)
            btn:setPositionX(sx + self.btnW * (idx - 1))
            self.arrowBtn:setFlipX(true)
            E_moveTo(btn, ccp(sx, sy), effTime)
            E_fadeIn(btn, effTime, function()
            end)
            local lb = tolua.cast(btn:getChildByTag(1101), "CCLabelTTF")
            E_fadeIn(lb, effTime)
            local redSp = tolua.cast(btn:getChildByTag(1102), "CCSprite")
            if redSp then
                E_fadeIn(redSp, effTime)
            end
            local sp = tolua.cast(btn:getChildByTag(1100), "CCSprite")
            E_fadeIn(sp, effTime)
        end
    end
end

-- 添加伸缩按钮
function mainUiBtnCtrl:addArrowBtn(parent, sy)
    self.arrowBtn = G_addSp(parent, ccp(G_SW - 35, sy - 20),
                            "ac_lhlj_btn_open.png", {
        anchorCcp = ccp(0.5, 0.5),
        touchNum = 3,
        layerNum = self.layerNum,
        callFun = function()
            self:moveBtnEff(1)
        end
    })
    self.arrowBtn:setFlipX(true)
end

function mainUiBtnCtrl:tick()
    for k,v in pairs(self.redSpList) do
        v.redSp:setVisible(v.redFun())
    end
end

function mainUiBtnCtrl:refreshBtnList()
    self:init(self.parent, self.layerNum)
end

function mainUiBtnCtrl:getBtnByTag(tag)
    if tag and self.btnNode:getChildByTag(tag) then
        return self.btnNode:getChildByTag(tag)
    end
end

