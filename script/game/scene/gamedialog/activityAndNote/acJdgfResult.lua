acJdgfResult=newSmallDialog:new()

function acJdgfResult:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    G_ap("public/acLhlj/acLhljImage1")
	return nc
end

function acJdgfResult:initOtherParams(params)
    self.isWin = params.isWin or 2  -- 1=胜利, 2=失败
    self.mapIndex = params.mapIndex or 1
    self.reward = params.reward or {}
    self.parentDialog = params.parentDialog  -- 父对话框引用，用于回调
end

function acJdgfResult:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end
    self.vo = acJdgfVoApi:getAcVo()
    local blackMask = G_addBlackLayer(self.bgLayer, 100)

    -- -- 点击遮罩关闭（可选）
    -- local closeFunc = function()
    --     -- self:closeNew()
    -- end
    -- local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(G_SW,G_SH), {callFun = closeFunc,opacity = 0,layerNum = self.layerNum ,anchorCcp = ccp(0,0)})

    -- 复用 lhljBoxBattleResult 的资源
    local title_str, bg_str, tips_str
    
    if self.isWin == 1 then
        title_str = "ac_lhlj_barena_win_"..G_getLS("cn","en")..".png"
        tips_str = getlocal("ac_jdgf_result_tips1")  -- 胜利提示文字
    else
        title_str = "ac_lhlj_barena_lose_"..G_getLS("cn","en")..".png"
        tips_str = getlocal("ac_jdgf_result_tips2")  -- 失败提示文字
    end
    
    -- 创建标题
    local tx = self.isWin == 1 and 371 or 295
    local titleBg = G_addSp(self.bgLayer, ccp(G_SW / 2, G_SH - tx), title_str, {anchorCcp = ccp(0.5,1)})
    
    -- 创建提示文字
    self.gxhd = G_addWrapLb(self.bgLayer, ccp(G_SW / 2,G_SH- 567), tips_str, G_getLS(20,16), G_SW, {anchorCcp=ccp(0.5,0.5), lbType="center"})
    
    -- 根据胜负状态初始化不同的视图
    if self.isWin == 1 then
        self:initWinView()
    else
        self:initFailView()
    end
    self:refreshUI()
end

-- 胜利视图：显示挑战次数和按钮
function acJdgfResult:initWinView()

    local function nextLevelFunc()
        self:onNextLevel()
    end
    self.nextBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW / 2 - 30.5,G_SH - 653), getlocal("xxl_fight_lb16"), 
                             "newUI_btn5.png", "newUI_btn5.png", nextLevelFunc, {anchorCcp=ccp(1,1)})
    
    -- 退出按钮  
    local function exitFunc()
        self:onExit()
    end
    local  exitBtn,exitMenu,exitLb = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW / 2 + 30.5, G_SH - 653), getlocal("exit"), 
                             "newUI_btn6.png", "newUI_btn6.png", exitFunc, {anchorCcp=ccp(0,1)})
    self.exitBtn = exitBtn

    local se_node_gem = G_addNode(self.nextBtn, ccp(0, G_getH(self.nextBtn) + 18), {
        anchorCcp = ccp(0.5, 0.5),
    })
    self.ctLb = G_addLb(se_node_gem, ccp(0,0), getlocal("super_weapon_challenge_num").. acJdgfVoApi:getChangeTicketNum(),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})

    local addClick = function()
        acJdgfVoApi:buyItem(self.layerNum,function()
            self:refreshUI()
        end)
    end
    local ct_add = G_addSp(se_node_gem,ccp(G_getPx(self.ctLb)+G_getW(self.ctLb)+5,0),"newUI_plusBtn.png",{scale=0.7,layerNum = self.layerNum,callFun = addClick,anchorCcp = ccp(0,0.5),tag = 2})
    local mW = G_getW(self.ctLb, true) + G_getW(ct_add,true) + 5
    se_node_gem:setContentSize(CCSizeMake(mW, 1))
    se_node_gem:setPositionX(G_getW(self.nextBtn) * 0.5)
    se_node_gem:setAnchorPoint(ccp(0.5, 0.5))

    if acJdgfVoApi:isDone() then
        self.nextBtn:setVisible(false)
        exitMenu:setPositionX(G_SW / 2 - 78)
        self.gxhd:setString(getlocal("ac_yjxd_result_zhuhe"))
    end
end

-- 失败视图：显示挑战次数和按钮
function acJdgfResult:initFailView()
    local function nextLevelFunc()
        self:onRestart()
    end
    self.nextBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW / 2 - 30.5,G_SH - 653), getlocal("signAgainBtn"), 
                             "newUI_btn4.png", "newUI_btn4.png", nextLevelFunc, {anchorCcp=ccp(1,1)})
    
    -- 退出按钮  
    local function exitFunc()
        self:onExit()
    end
    self.exitBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW / 2 + 30.5, G_SH - 653), getlocal("exit"), 
                             "newUI_btn6.png", "newUI_btn6.png", exitFunc, {anchorCcp=ccp(0,1)})


    local se_node_gem = G_addNode(self.nextBtn, ccp(0, G_getH(self.nextBtn) + 18), {
        anchorCcp = ccp(0.5, 0.5),
    })
    self.ctLb = G_addLb(se_node_gem, ccp(0,0), getlocal("super_weapon_challenge_num").. acJdgfVoApi:getChangeTicketNum(),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})

    local addClick = function()
        acJdgfVoApi:buyItem(self.layerNum,function()
            self:refreshUI()
        end)
    end
    local ct_add = G_addSp(se_node_gem,ccp(G_getPx(self.ctLb)+G_getW(self.ctLb)+13,0),"newUI_plusBtn.png",{scale=0.7,layerNum = self.layerNum,callFun = addClick,anchorCcp = ccp(0,0.5),tag = 2})
    local mW = G_getW(self.ctLb, true) + G_getW(ct_add,true) + 13
    se_node_gem:setContentSize(CCSizeMake(mW, 1))
    se_node_gem:setPositionX(G_getW(self.nextBtn) * 0.5)
    se_node_gem:setAnchorPoint(ccp(0.5, 0.5))
end

-- 下一关按钮点击
function acJdgfResult:onNextLevel()
    -- 请求进入下一关
    if acJdgfVoApi:getChangeTicketNum() <= 0 then
        G_showTipsDialog(getlocal("backstage30055"))
        return
    end
    local nextMapIndex = self.mapIndex + 1
    acJdgfVoApi:requestEnterLevel(nextMapIndex, function()
         -- 如果有父对话框，通知它进入下一关
         if self.parentDialog and self.parentDialog.gotoNextLevel then
            self.parentDialog:gotoNextLevel(nextMapIndex)
        end
        -- 关闭结果界面
        self:closeNew()
    end)
end

-- 重新开始按钮点击
function acJdgfResult:onRestart()
    -- 请求重新开始当前关卡
    if acJdgfVoApi:getChangeTicketNum() <= 0 then
        G_showTipsDialog(getlocal("backstage30055"))
        return
    end
    acJdgfVoApi:requestEnterLevel(self.mapIndex, function()
         -- 如果有父对话框，通知它重新开始
        if self.parentDialog and self.parentDialog.restartGame then
            self.parentDialog:restartGame()
        end
        -- 关闭结果界面
        self:closeNew()
    end)
end

-- 退出按钮点击
function acJdgfResult:onExit()
    -- 请求结束游戏
    -- acJdgfVoApi:requestRoundOver(self.mapIndex, self.isWin == 1 and 1 or 2, function()
    --     eventDispatcher:dispatchEvent("jdgf.message", {type = "refresh"})
         -- 如果有父对话框，关闭它
        if self.parentDialog and self.parentDialog.close then
            self.parentDialog:close()
        end
        -- 关闭结果界面
        self:closeNew()
    -- end)
end

function acJdgfResult:refreshUI()
    self.ctLb:setString(getlocal("super_weapon_challenge_num").. acJdgfVoApi:getChangeTicketNum())
    self.nextBtn:setEnabled(acJdgfVoApi:getChangeTicketNum() > 0)
end

function acJdgfResult:dispose()
    G_rp("public/acLhlj/acLhljImage1")
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    -- 清理引用
    self.parentDialog = nil
end
