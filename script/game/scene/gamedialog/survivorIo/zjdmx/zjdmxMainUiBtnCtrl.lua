-- 主界面按钮控制器
zjdmxMainUiBtnCtrl = {
    btnW = 100,
    showStateTb = {} --当前展开状态，1展开，0收缩
}

function zjdmxMainUiBtnCtrl:dispose()
    self.showBtnList = {}
    self.btnNode = nil
    self.showStateTb = {}
end

-- 展开还是收缩
function zjdmxMainUiBtnCtrl:init(parent, layerNum)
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
                    zjdmxVoApi:sockRequest("get",{},function()
                        require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/zjdmxCzlbSD"
                        local td = zjdmxCzlbSD:new()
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
                    return zjdmxVoApi:canDraw_czlb()
                end,
                showFun = function()
                    local able = zjdmxVoApi:isFuncOpen(5)
                    return able or false
                end,
                moveIdx = 1
            }, {
                index = 2,
                name = "mainRank",
                icon = "ac_lhlj_055d.png",
                clkFun = function()
                    -- zjdmxVoApi:sockRequest("get",{},function()
                        zjdmxVoApi:showRankSD(layerNum + 1)
                    -- end)
                end,
                showFun = function()
                    return true
                end,
                moveIdx = 1
            }, {
                index = 1,
                name = "mainUI_btn_name_jj",
                icon = "zjdmx_help_btnIcon.png",
                clkFun = function()
                    zjdmxVoApi:showHelpSD(layerNum + 1)
                end,
                showFun = function()
                    local vo = zjdmxVoApi:getVo()

                    local checkpointId = zjdmxVoApi:getCheckPointPassedLv() -- 当前通关数
                    local needPassId = zjdmxVoApi:getShowHelpLv() -- 需要通关的等级
                    return checkpointId <= needPassId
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
                name = "zjdmx_chapterBtn",
                icon = "ac_lhlj_btn_xh.png",
                clkFun = function()
                    print("clk")
                    zjdmxVoApi:showChapterSD(self.layerNum)
                end,
                showFun = function()
                    local able = zjdmxVoApi:isFuncOpen(1)
                    return able or false
                end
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
                local sx = G_SW - 60 - (k1 - 1) * self.btnW
            if k1 == 1 then
                -- 添加伸缩按钮
                addX = 50
                self:addArrowBtn(self.btnNode)
            end
            for k2, v2 in pairs(v1) do
                local sy = G_SH - 90 - (k2 - 1) * 95 - addX
                local btn = G_addSp(self.btnNode, ccp(sx, sy), v2.icon, {
                    anchorCcp = ccp(0.5, 0.5),
                    touchNum = 3,
                    layerNum = layerNum,
                    callFun = v2.clkFun,
                    tag = v2.tag
                })
                btn:setScale(0.85)
                if v2.name and v2.name ~= "" then
                    G_addSp(btn, ccp(G_getW(btn) * 0.5, 10), "ac_lhlj_tx_f.png",
                            {
                        anchorCcp = ccp(0.5, 0.5),
                        tag = 1100
                    })
                    G_addWrapLb(btn, ccp(G_getW(btn) * 0.5, 10),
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

    local function addBtn2(cfg, isTop)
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
                self.chapterBtn = btn --这里写死了，只会有一个按钮，如果多个按钮需要加判断才能获取到指定关卡按钮
                
                -- local flag,pass = zjdmxVoApi:isUnlockFight()
                -- btn:setVisible(pass)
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
    addBtn2(bottomBarCfg, false)

    return self.btnNode
end

function zjdmxMainUiBtnCtrl:showChapterBtn()
    if self.chapterBtn then
        self.chapterBtn:setVisible(true)
    end
end

function zjdmxMainUiBtnCtrl:hideChapterBtn()
    -- if self.chapterBtn then
    --     self.chapterBtn:setVisible(false)
    -- end
end

function zjdmxMainUiBtnCtrl:moveBtnEff(moveIdx, effTime)
    local effTime = effTime or 0.5
    if effTime>0 then
        self.showStateTb[moveIdx] = self.showStateTb[moveIdx]==1 and 0 or 1
    end
    for idx, btn in pairs(self.showBtnList[moveIdx]) do
        local isShow = btn:isVisible()
        local sx = G_getPx(btn)
        local sy = G_getPy(btn)
        if btn:isVisible() == true then
            E_moveTo(btn, ccp(sx, sy + self.btnW * (idx - 1)), effTime)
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
            self.arrowBtn:setFlipY(false)
        else
            btn:setAnchorPoint(ccp(0.5,0.5))
            btn:setVisible(true)
            btn:setPositionY(sy + self.btnW * (idx - 1))
            self.arrowBtn:setFlipY(true)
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
function zjdmxMainUiBtnCtrl:addArrowBtn(parent, sy)
    self.arrowBtn = G_addSp(parent, ccp(G_SW - 60, G_SH-75),
                            "zjdmx_mainUI_arrowBtn.png", {
        anchorCcp = ccp(0.5, 0.5),
        touchNum = 3,
        layerNum = self.layerNum,
        callFun = function()
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:moveBtnEff(1)
        end
    })
    self.arrowBtn:setFlipY(true)
end

function zjdmxMainUiBtnCtrl:tick()
    for k,v in pairs(self.redSpList) do
        v.redSp:setVisible(v.redFun())
    end
end

function zjdmxMainUiBtnCtrl:refreshBtnList()
    self:init(self.parent, self.layerNum)
end

function zjdmxMainUiBtnCtrl:getBtnByTag(tag)
    if tag and self.btnNode:getChildByTag(tag) then
        return self.btnNode:getChildByTag(tag)
    end
end

