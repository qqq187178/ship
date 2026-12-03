-- --营救行动
acYjxdDialog = commonDialog:new()

function acYjxdDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    G_ap("public/acYjxd/acYjxd")
    G_ap("public/acYjxd/acYjxd1")
    G_ap("public/acYjxd/acYjxd2")
    G_ap("public/acYjxd/acYjxd3")
    G_ap("public/acYjxd/acYjxdPlist1")


    self.bgLayer = nil
    self.layerNum = nil 
    return nc
end 

function acYjxdDialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.yjxd then
            acYjxdVoApi:updateData(sData.data.yjxd)
            self:initTitle()
        end
    end
    socketHelper:yjxd_refresh(realSwitchSubTab)
end

function acYjxdDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg

    --背景
    local bkg = G_addSp_noPlist(self.bgLayer, "public/acYjxd/ac_yjxd_win_bg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=2})
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

    -- 添加两个烟雾
    G_addOneEff(bkg, ccp(bkg:getContentSize().width - 100, bkg:getContentSize().height  - 200), 10, "ac_yjxd_ywy_", {startIdx = 1,isOne = false,scale = 2, delay = 0.1, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})

    G_addOneEff(bkg, ccp(200, bkg:getContentSize().height  - 250), 10, "ac_yjxd_ywz_", {startIdx = 1,isOne = false, scale = 2, delay = 0.1, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
 
    -- 活动时间
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),22)
	acLabel:setAnchorPoint(ccp(0.5, 1))
	acLabel:setPosition(bkgW/2, bkgH -5)
    bkg:addChild(acLabel)

    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
	local timeLabel = GetTTFLabel(timeStr,22)
    timeLabel:setAnchorPoint(ccp(0.5,1))
	timeLabel:setPosition(ccp(bkgW/2, bkgH - 30))
    bkg:addChild(timeLabel)

    -- info 按钮
    G_addInfoBtn(bkg, self.layerNum, ccp(G_getW(bkg) - 25, G_getH(bkg) - 35), 12, "ac_yjxd_info", {childNum=2, anchorCcp=ccp(1, 0.5), paramTb={{},{cfg.dailyPropNum},{},{},{},{},{}}})

    local bottomsp = G_addSp(bkg, ccp(G_getW(bkg) / 2, 80), "ac_yjxd_game_bg.png", {anchorCcp=ccp(0.5, 0)})
    --开始按钮
    local function beginCallback()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        acYjxdVoApi:cleanShipInfo()
        acYjxdVoApi:cleanHeroInfo()
        acYjxdVoApi:cleanAllShipInfo()
        acYjxdVoApi:cleanAllHeroInfo()
        if  acYjxdVoApi:getNowThemId() > 4 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),28)
            return
        end
        local NowbuyNum = vo.buyTicketNum
        local nextNum =  NowbuyNum + 1
        if nextNum > SizeOfTable(vo.acCfg.cost) then
            nextNum = SizeOfTable(vo.acCfg.cost)
        end

        if  acYjxdVoApi:getNowThemId() > 4 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),28)
            return
        end
         --判断所需物品数量是否充足
        local function sureCallBack()
            local function showShipCall(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.yjxd then
                    acYjxdVoApi:updateData(sData.data.yjxd)
                    if sData.data.yjxd.showShip then
                        local buynum = vo.buyTicketNum
                        if buynum > SizeOfTable(vo.acCfg.cost) then
                            buynum = SizeOfTable(vo.acCfg.cost)
                        end
                        if  vo.yjxd_p1 <= 0 and buynum > 0 then
                            playerVoApi:setGems(playerVoApi:getGems() - vo.acCfg.cost[buynum])
                        end
                        self.beginBtn:setVisible(false)

                        self.beginBtn:setEnabled(false)
                        self.rebeginBtn:setVisible(true)
                        self.contionBtn:setVisible(true)
                        self:updateUI()
                        require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdSelectDialog"
                        local td = acYjxdSelectDialog:new()
                        local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_yjxd_select"), true, self.layerNum+1);
                        sceneGame:addChild(dialog, self.layerNum + 1)
                    end
                end
            end
            if vo.yjxd_p1 > 0 then
                socketHelper:yjxd_showShip(showShipCall, 1)
            else
                socketHelper:yjxd_showShip(showShipCall, 1, vo.acCfg.cost[nextNum])
            end
        end
        local function rechargeSureCallBack()
            --去充值界面
            if G_checkClickEnable()==false then
                do
                    return
                end
            end
            G_closeAllCommonDialog()
            local laylerNum = 25
            vipVoApi:showRechargeDialog(laylerNum)    
        end
        if vo.yjxd_p1 > 0 then
            sureCallBack()
            --smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_yjxd_sure_to_usebook"),nil,self.layerNum+1)
        elseif  vo.yjxd_p1 <= 0  and playerVo.gems >= vo.acCfg.cost[nextNum] then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_hhjj_lb16",{vo.acCfg.cost[nextNum]}),nil,self.layerNum+1)
        elseif vo.yjxd_p1 <= 0 and playerVo.gems < vo.acCfg.cost[nextNum] then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_xrqd_lab24",{vo.acCfg.cost[nextNum]}),nil,self.layerNum+1)
        end
    end
    self.beginBtn = G_addBtn(bkg, self.layerNum, ccp(bkgW/2, G_isIPad(460,360)) , "", "ac_yjxd_game_rebegin.png", "ac_yjxd_game_rebegin.png", beginCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})
    --G_addOneEff(self.beginBtn, ccp(self.beginBtn:getContentSize().width/ 2, self.beginBtn:getContentSize().height- 85), 10, "ac_yjxd_cx_bz_", {startIdx = 1,isOne = false, delay = 0.1, childNum=1, blendInfo={GL_ZERO,GL_ZERO}, isblend = true})
    G_addOneEff(self.beginBtn, ccp(self.beginBtn:getContentSize().width/ 2, 80), 10, "ac_yjxd_cx_lz_", {startIdx = 1,isOne = false, delay = 0.1, childNum=1,scale = 2, blendInfo={GL_SRC_ALPHA,GL_ONE}})

    local btnbg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_yjxd_game_lbbg.png",CCRect(65, 12, 2, 1),function()end)
    btnbg:setTouchPriority(-(self.layerNum-1)*2)
    local rect=CCSizeMake(132, 50)
    btnbg:setContentSize(rect)
    btnbg:setPosition(ccp(self.beginBtn:getContentSize().width /2 , 30))
    self.beginBtn:addChild(btnbg , 2)
    G_addWrapLb(btnbg, ccp(btnbg:getContentSize().width/2, btnbg:getContentSize().height/2), getlocal("ac_yjxd_game_begin"), G_getLS(20, 18), 130, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center"})

    --重新开始
    local function rebeginCallback()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        acYjxdVoApi:cleanShipInfo()
        acYjxdVoApi:cleanHeroInfo()
        acYjxdVoApi:cleanAllShipInfo()
        acYjxdVoApi:cleanAllHeroInfo()
        local NowbuyNum = vo.buyTicketNum
        local nextNum =  NowbuyNum + 1
        if nextNum > SizeOfTable(vo.acCfg.cost) then
            nextNum = SizeOfTable(vo.acCfg.cost)
        end

        if  acYjxdVoApi:getNowThemId() > 4 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),28)
            return
        end
         --判断所需物品数量是否充足
        local function sureCallBack()
            local function showShipCall(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.yjxd then
                    acYjxdVoApi:updateData(sData.data.yjxd)
                    if sData.data.yjxd.showShip then
                        local buynum = vo.buyTicketNum
                        if buynum > SizeOfTable(vo.acCfg.cost) then
                            buynum = SizeOfTable(vo.acCfg.cost)
                        end
                        if  vo.yjxd_p1 <= 0 and buynum > 0 then
                            playerVoApi:setGems(playerVoApi:getGems() - vo.acCfg.cost[buynum])
                        end
                        self:updateUI()
                        require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdSelectDialog"
                        local td = acYjxdSelectDialog:new()
                        local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_yjxd_select"), true, self.layerNum+1);
                        sceneGame:addChild(dialog, self.layerNum + 1)
                    end
                end
            end
            if vo.yjxd_p1 > 0 then
                socketHelper:yjxd_showShip(showShipCall, 1)
            else
                socketHelper:yjxd_showShip(showShipCall, 1, vo.acCfg.cost[nextNum])
            end
        end
        local function rechargeSureCallBack()
            --去充值界面
            if G_checkClickEnable()==false then
                do
                    return
                end
            end
            G_closeAllCommonDialog()
            local laylerNum = 25
            vipVoApi:showRechargeDialog(laylerNum)    
        end
        if vo.yjxd_p1 > 0 then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_yjxd_sure_to_usebook"),nil,self.layerNum+1)
        elseif  vo.yjxd_p1 <= 0  and playerVo.gems >= vo.acCfg.cost[nextNum] then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_hhjj_lb16",{vo.acCfg.cost[nextNum]}),nil,self.layerNum+1)
        elseif vo.yjxd_p1 <= 0 and playerVo.gems < vo.acCfg.cost[nextNum] then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_xrqd_lab24",{vo.acCfg.cost[nextNum]}),nil,self.layerNum+1)
        end
    end
    self.rebeginBtn = G_addBtn(bkg, self.layerNum, ccp(200, G_isIPad(400,300)), "", "ac_yjxd_game_rebegin.png", "ac_yjxd_game_rebegin.png", rebeginCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})
    --G_addOneEff(self.rebeginBtn, ccp(self.rebeginBtn:getContentSize().width/ 2, self.rebeginBtn:getContentSize().height- 85), 10, "ac_yjxd_cx_bz_", {startIdx = 1,isOne = false, delay = 0.1, childNum=1, blendInfo={GL_ZERO,GL_ZERO}, isblend = true})
    G_addOneEff(self.rebeginBtn, ccp(self.rebeginBtn:getContentSize().width/ 2, 80), 10, "ac_yjxd_cx_lz_", {startIdx = 1,isOne = false, delay = 0.1, childNum=1,scale = 2, blendInfo={GL_SRC_ALPHA,GL_ONE}})

    local rebtnbg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_yjxd_game_lbbg.png",CCRect(65, 12, 2, 1),function()end)
    rebtnbg:setTouchPriority(-(self.layerNum-1)*2)
    local rect=CCSizeMake(132, 50)
    rebtnbg:setContentSize(rect)
    rebtnbg:setPosition(ccp(self.rebeginBtn:getContentSize().width /2 , 30))
    self.rebeginBtn:addChild(rebtnbg , 2)
    G_addWrapLb(rebtnbg, ccp(rebtnbg:getContentSize().width/2, rebtnbg:getContentSize().height/2), getlocal("ac_yjxd_game_rebegin"), G_getLS(20, 18), 130, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center"})
    -- 继续按钮
    local function continueCallback()
        if vo.status == 2 then
            if vo.yjxd_p4 <= 0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yjxd_have_no_fuhuo"),28)
            else
                local function sureCallBack()
                    local function realSwitchSubTab(fn,data)
                        local ret,sData = base:checkServerData(data)
                        if ret == true and sData.data.yjxd then
                            acYjxdVoApi:updateData(sData.data.yjxd)
                            self:updateUI()
                            require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdMapDialog"
                            local td = acYjxdMapDialog:new()
                            local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_yjxd_map",{cfg.levelList[vo.themeInfo.aid].fid}), true, self.layerNum+1);
                            sceneGame:addChild(dialog, self.layerNum + 1)
                        end
                    end
                    socketHelper:yjxd_fuhuo(realSwitchSubTab)
                end
                if acYjxdVoApi:isAllShipDead() == false then
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_yjxd_sure_tofuhuo"),nil,self.layerNum+1)
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yjxd_alldead_sure_tofuhuo"),28)
                end           
            end
        elseif vo.selectNum < 3 then
            local function showShipCall(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.yjxd then
                    acYjxdVoApi:updateData(sData.data.yjxd)
                    if sData.data.yjxd.showShip then
                        self:updateUI()
                        require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdSelectDialog"
                        local td = acYjxdSelectDialog:new()
                        local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_yjxd_select"), true, self.layerNum+1);
                        sceneGame:addChild(dialog, self.layerNum + 1)
                    end
                end
            end
            socketHelper:yjxd_showShip(showShipCall,0)  
        else
            require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdMapDialog"
            local td = acYjxdMapDialog:new()
            local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_yjxd_map",{cfg.levelList[vo.themeInfo.aid].fid}), true, self.layerNum+1);
            sceneGame:addChild(dialog, self.layerNum + 1)
        end    
    end
    self.contionBtn = G_addBtn(bkg, self.layerNum, ccp(440, G_isIPad(400,300)), "", "ac_yjxd_game_bengin.png", "ac_yjxd_game_bengin.png", continueCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2}) 
    --G_addOneEff(self.contionBtn, ccp(self.contionBtn:getContentSize().width/ 2 - 5, self.contionBtn:getContentSize().height- 85), 10, "ac_yjxd_jx_bz_", {startIdx = 1,isOne = false, delay = 0.1, childNum=1, blendInfo={GL_ZERO,GL_ZERO}, isblend = true})
    G_addOneEff(self.contionBtn, ccp(self.contionBtn:getContentSize().width/ 2, 80), 10, "ac_yjxd_jx_lz_", {startIdx = 1,isOne = false, delay = 0.1, childNum=1,scale = 2, blendInfo={GL_SRC_ALPHA,GL_ONE}})

    local cobtnbg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_yjxd_game_lbbg.png",CCRect(65, 12, 2, 1),function()end)
    cobtnbg:setTouchPriority(-(self.layerNum-1)*2)
    local rect=CCSizeMake(132, 50)
    cobtnbg:setContentSize(rect)
    cobtnbg:setPosition(ccp(self.rebeginBtn:getContentSize().width /2 + 10 , 30))
    self.contionBtn:addChild(cobtnbg , 2)
    G_addWrapLb(cobtnbg, ccp(cobtnbg:getContentSize().width/2, cobtnbg:getContentSize().height/2), getlocal("ac_yjxd_game_continue"), G_getLS(20, 18), 130, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center"})
    --按钮结束
    if vo and vo.status and vo.status == 0 then
        self.beginBtn:setVisible(true)
        self.beginBtn:setEnabled(true)
        self.rebeginBtn:setVisible(false)
        self.contionBtn:setVisible(false)
    else
        self.beginBtn:setVisible(false)

        self.beginBtn:setEnabled(false)
        self.rebeginBtn:setVisible(true)
        self.contionBtn:setVisible(true)
    end

    --排行榜
    local function rankCallback()
        local function showRank(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.yjxd then
                acYjxdVoApi:updateData(sData.data.yjxd)
                require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdRankDialog"
                local td = acYjxdRankDialog:new()
                if sData.data.allRankList then
                    td:setData(sData.data.allRankList)
                end
                local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_yjxd_rank"), true, self.layerNum+1);
                sceneGame:addChild(dialog, self.layerNum + 1)
            end
        end
        socketHelper:yjxd_ranklist(showRank)
    end
    G_addBtn(bkg, self.layerNum, ccp(bkgW-50, bkgH - 160), "", "ac_yjxd_btn_rank.png", "ac_yjxd_btn_rank.png", rankCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})
    local time = 2*86400 - (base.serverTime - (vo.st + (acYjxdVoApi:getNowThemId() - 1) * 2 * 86400))
    self.lasttimeLb = G_addLb(bkg, ccp(bkgW-20 ,bkgH - 200), getlocal(GetTimeStrWithMinUnit(time)), G_getLS(22,18), {anchorCcp=ccp(1,0.5)})
    self.lasttimeLb:setColor(ccc3(0,0,0))
    local mainstr = "ac_yjxd_rank_tab_"..acYjxdVoApi:getNowThemId()
    self.mainLb = G_addLb(bkg, ccp(bkgW-20 ,bkgH - 230), getlocal(mainstr), G_getLS(22,18), {anchorCcp=ccp(1,0.5)})
    if acYjxdVoApi:getNowThemId() > 4 then
        self.mainLb:setVisible(false)
    end
    self.mainLb:setColor(ccc3(0,0,0))
    --成就按钮(任务)
    local function taskCallback()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdTaskDialog"
        local td = acYjxdTaskDialog:new()
        local dialog = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_yjxd_task"), true, self.layerNum+1);
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local taskBtn = G_addBtn(bkg, self.layerNum, ccp(bkgW-50, bkgH - 280), "", "ac_yjxd_btn_gift.png", "ac_yjxd_btn_gift.png", taskCallback, {anchorCcp=ccp(0.5,0.5), childNum=2, touchNum = 2})
    self.redicon = G_addSp(taskBtn, ccp(taskBtn:getContentSize().width - 25, 35), "newNumBg.png",{scale=1, tag = 101})
    self.redicon:setVisible(false)
    local rd = FormatItem({yjxd={{p1=0,index=1}}}, true ,true)[1]
    local sp1 = G_addItem(bkg, self.layerNum, ccp(30, 190), 50, rd, {isNoBg=true, touchNum = 3})
    self.lb1 = G_addLb(bkg, ccp(sp1:getPositionX()+sp1:getContentSize().width*0.65,sp1:getPositionY()), vo.yjxd_p1, 22)

    -- label们
    self.heihtRanklb = G_addWrapLb(bkg, ccp(30, 150), getlocal("ac_yjxd_higher_rank",{vo.themeInfo.maxfloor}), G_getLS(20, 16), 550, {anchorCcp=ccp(0,0.5), childNum=2, lbType="left"})
    self.heihtScore = G_addWrapLb(bkg, ccp(30, 120), getlocal("ac_yjxd_higher_score",{vo.themeInfo.maxscore}), G_getLS(20, 16), 550, {anchorCcp=ccp(0,0.5), childNum=2, lbType="left"})

    if G_isIPad(1,2) == 1 then
        sp1:setPositionY(366)
        self.lb1:setPositionY(366)
        self.heihtRanklb:setPositionY(326)
        self.heihtScore:setPositionY(296)
    end
end


function acYjxdDialog:tick()
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    local time = 2*86400 - (base.serverTime - (vo.st + (acYjxdVoApi:getNowThemId() - 1) * 2 * 86400))
    if time < 0 then
        time = 0
    end
    if tolua.cast(self.lasttimeLb,"CCLabelTTF") then
        if time > 0 then
            self.lasttimeLb:setString(getlocal(GetTimeStrWithMinUnit(time)))
        else
            self.lasttimeLb:setString(getlocal("activity_ljczsjb_desc3"))
        end
    end


    local mainstr = "ac_yjxd_rank_tab_"..acYjxdVoApi:getNowThemId()
    if tolua.cast(self.lasttimeLb,"CCLabelTTF") then
        self.mainLb:setString(getlocal(mainstr))
        if  acYjxdVoApi:getNowThemId() > 4 then
            self.mainLb:setVisible(false)
        end
    end
    if tolua.cast(self.redicon,"CCSprite") then
        if acYjxdVoApi:canReward() == true then
            self.redicon:setVisible(true)
        else
            self.redicon:setVisible(false)
        end
    end
    

    if acYjxdVoApi:getCileiIsBoss() == true and vo.themeInfo.step == 3 then
        self.beginBtn:setVisible(true)
        self.beginBtn:setEnabled(true)
        self.rebeginBtn:setVisible(false)
        self.contionBtn:setVisible(false)
    else
        if vo and vo.status and vo.status == 0 then
            if self.beginBtn ~= nil then 
                self.beginBtn:setVisible(true)
                self.beginBtn:setEnabled(true)
            end
            if self.rebeginBtn ~= nil then
                self.rebeginBtn:setVisible(false)
            end
            if self.contionBtn ~= nil then
                self.contionBtn:setVisible(false)
            end
        else
            if self.beginBtn ~= nil then 
                self.beginBtn:setVisible(false)
                self.beginBtn:setEnabled(false)
            end
            if self.rebeginBtn ~= nil then
                self.rebeginBtn:setVisible(true)
            end
            if self.contionBtn ~= nil then
                self.contionBtn:setVisible(true)
            end
        end
    end

    self:updateUI()
end

function acYjxdDialog:updateUI()
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    if tolua.cast(self.lb1,"CCLabelTTF") then
        self.lb1:setString(vo.yjxd_p1)
    end

    if tolua.cast(self.heihtRanklb,"CCLabelTTF") then
        if acYjxdVoApi:getNowThemId() ~= vo.themeId then
            self.heihtRanklb:setString(getlocal("ac_yjxd_higher_rank",{0}))
        else
            self.heihtRanklb:setString(getlocal("ac_yjxd_higher_rank",{vo.themeInfo.maxfloor}))

        end
    end

    if tolua.cast(self.heihtScore,"CCLabelTTF") then
        if acYjxdVoApi:getNowThemId() ~= vo.themeId then
            self.heihtScore:setString(getlocal("ac_yjxd_higher_score",{0}))
        else
            self.heihtScore:setString(getlocal("ac_yjxd_higher_score",{vo.themeInfo.maxscore}))
        end
    end
end

function acYjxdDialog:dispose()
    self.ranklist = nil 
    self.contionBtn = nil
    self.beginBtn= nil
    self.rebeginBtn = nil
    self.heihtRanklb = nil 
    self.heihtScore = nil 
    self.lasttimeLb = nil
    self.redicon  = nil 
    self.lb1 = nil 
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    G_rp("public/acYjxd/acYjxd")
    G_rp("public/acYjxd/acYjxd1")
    G_rp("public/acYjxd/acYjxd2")
    G_rp("public/acYjxd/acYjxd3")
    G_rp("public/acYjxd/acYjxdPlist1")
    
end