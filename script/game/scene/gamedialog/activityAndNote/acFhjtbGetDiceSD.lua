-- 活动复活节探宝 前往获取骰子的弹板
require "luascript/script/game/gamemodel/activity/acBundleVoApi"
acFhjtbGetDiceSD=newSmallDialog:new()

function acFhjtbGetDiceSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.tvW = 540

    G_ap("public/daily_task_image_2016")
    G_ap("public/acGroupImages/acGroup_ZHP") -- 图标背景
    G_ap("public/acXygj/acXygjImage")    -- 购买途径用到的图片
    G_ap("public/acGroupImages/acGroup_enterIcon") -- 各种图标

	return nc
end

function acFhjtbGetDiceSD:dispose(key)
    G_rp("public/daily_task_image_2016")
    G_rp("public/acXygj/acXygjImage")
    G_rp("public/acGroupImages/acGroup_ZHP")
    G_rp("public/acGroupImages/acGroup_enterIcon")


    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

end

function acFhjtbGetDiceSD:initOtherParams(params)
    if params.bkg then
        self.bkg = params.bkg
    end
    
    if params.bkgRect then
        self.bkgRect = params.bkgRect
    end

    if params.bottomDeco then
        self.bottomDeco = params.bottomDeco
    end

    if params.closeBtnPic then
        self.closeBtnPic = params.closeBtnPic
    end

    if params.tvW then
        self.tvW = params.tvW
    end

    if params.gotoFun then
        self.gotoFun = params.gotoFun
    end

    if params.buyCallFun then
        self.buyCallFun = params.buyCallFun
    end
end

function acFhjtbGetDiceSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)

    -- wType : 1为常驻功能, 没有则是活动
    self.showData = {
        tjlb={key = "tjlb", name = "activity_tjlb_title", icon = "acGroup_icon_tjlb.png",isAc = false, switch = base.tjlb, lvLimit = 20},
        qghd={key = "qghd", name = "ac_qghd_title", icon = "acGroup_icon_qghd.png"},
        yjxd={key = "yjxd", name = "activity_yjxd_title", icon = "acGroup_icon_yjxd.png"},
        hby={key = "hby", name = "ac_hby_title", icon = "acGroup_icon_hby.png"},
        jszlg={key = "jszlg", name = "activity_jszlg_title", icon = "ac_jszlgEnter_jszlg.png"},
        dailyTask={key = "dailyTask", name = "dailyTaskPage", icon = "daily_active_box_5.png", iconBg = "blueBg.png", isAc=false,}, -- 日常任务
        lzjs={key = "lzjs", name = "activity_lzjs_title", name_GE="activity_lzjsv2_title", icon = "ac_2022FH_hby.png"}, -- 龙舟竞赛
        vipShop={key = "vipShop", name = "vipShop2_title", name_GE="vipShop2_title", icon = "vipshop2_enterIcon.png",isAc=false}, -- 龙舟竞赛
        fhjtb={key = "fhjtb", icon = "acGroup_icon_fhjtb.png"},
        rcxl3={key = "rcxl3", name = "activity_rcxl3_title", name_GE="activity_rcxl3_title", icon = "ac_rcxl3_enter_icon.png"},
        dbzb_1={key = "dbzb_1", name = "activity_dbzb_tab1", icon = "acGroup_icon_dbzb.png"},
        dbzb_2={key = "dbzb_2", name = "activity_dbzb_tab2", icon = "acGroup_icon_dbzb.png"},
        bbw={key="bbw",name="ac_bbw_title",name_GE="ac_bbw_title",icon="ac_gn7zn_bbw.png"},
        xrdz={key = "xrdz", name = "activity_xrdz_title", icon = "ac_2022SD_xrdz.png"},
        fqdzz={key = "fqdzz", name = "activity_fqdzz8_title", icon = "ac_zhpEnter_fqdzz.png"},
        hglx={key = "hglx", name = "activity_hglx_title", icon = "ac_2022CJ_hglx.png"},
        etjtb={key="etjtb",name = "activity_etjtb_title", name_GE = "activity_etjtb_title", icon= "acGroup_icon_etjtb.png"},
        kxz = {key = "kxz", name = "ac_kxz_title", name_GE = "ac_kxz_title",icon = "acGroup_icon_kxz.png"},--开箱子
        allianceDinner = {key = "allianceDinner", name = "acGroup_title_allianceDinner_1", name_GE = "acGroup_title_allianceDinner_1",icon = "acGroup_icon_jtsy.png"},
        ylbd = {key = "ylbd", name = "activity_ylbd_title", name_GE = "activity_ylbd_title",icon = "acGroup_icon_ylbd.png"},
        ycy = {key = "ycy",icon = "acGroup_icon_ycy.png"},--云春游
        pjlx = {key = "pjlx", name = "acb2024QM_pjlx_title", name_GE = "acb2024QM_pjlx_title",icon = "acGroup_getpjlx.png"},
        hllx = {key = "hllx", name = "ac_hllx_title", name_GE = "ac_hllx_title",icon = "acGroup_gethllx.png"},
        kxdllj = {key = "kxdllj", name = "acb2024QM_kxdllj_title", name_GE = "acb2024QM_kxdllj_title",icon = "acGroup_getkxdllj.png"},
        lhgf={key = "lhgf", icon= "acGroup_icon_lhgf.png", name = "activity_lhgf_title", name_GE = "activity_lhgf_title"},
        lhljBox = {key = "lhljBox", name = "activity_lhljBox_title", name_GE = "activity_lhljBox_title",icon = "acGroup_icon_lhlj.png"},
        gjwf = {key = "gjwf", name = "activity_gjwf_title", name_GE = "activity_gjwf_title",icon = "acGroup_icon_gjwf.png"},

        activeShop={key = "activeShop", icon = "acGroup_icon_activeShop.png"},
        hhjj={key = "hhjj", icon = "acGroup_icon_hhjj.png"},
        jjjg={key = "jjjg",icon = "acGroup_icon_jjjg.png"},
        sznczfl={key="sznczfl", icon="acGroup_icon_sznczfl.png", name = "ac_sznczfl_title_v8", name_GE = "ac_sznczfl_title_v8"},
        hhjs={key="hhjs", icon = "acGroup_icon_hhjs.png"},
        jntt={key="jntt", icon= "acGroup_icon_jntt.png"},
        nqct={key="nqct", icon="acGroup_icon_nqct.png"},
        dbzb={key = "dbzb_1", icon = "acGroup_icon_dbzb.png"},
        srcx={key = "srcx", icon = "acGroup_icon_xsnd.png"},  -- 双人成行
        yylm={key = "yylm", icon = "acGroup_icon_xsnd.png"}, -- 鱼跃龙门
        activeTask={key = "activeTask", icon = "acGroup_icon_activeTask.png", name="ac_activeTask_title"}, 
        zzjx2={key = "zzjx2", icon = "acGroup_icon_zzjx2.png", name="activity_zzjx2_title_v18"},
        flzk={key = "flzk", icon = "acGroup_icon_flzk.png"},
        xsnd={key = "xsnd", icon = "acGroup_icon_xsnd.png", name="activity_xsnd_title_v45"},
        wsjkh={key = "wsjkh", icon = "acGroup_icon_wsjkh.png"},
        tthq={key = "tthq", icon = "acGroup_icon_tthq.png", name = "ac_tthq2_title", name_GE = "ac_tthq2_title"},
        qgjz={key = "qgjz", icon = "acGroup_icon_qgjz.png"},
        xyc={key = "xyc", icon= "acGroup_icon_xyc.png"},
        lmzj={key = "lmzj", icon = "acGroup_icon_qgjz.png", name = "activity_lmzj_title", name_GE = "activity_lmzj_title"},
        lmzj2={key = "lmzj2", icon = "acGroup_icon_qgjz.png", name = "activity_lmzj_title", name_GE = "activity_lmzj_title"},
        xrzz={key = "xrzz", icon = "acGroup_icon_xrzz.png", name = "activity_xrzz_title", name_GE = "activity_xrzz_title"},
        jyzdy={key = "jyzdy", icon = "acGroup_icon_jyzdy.png", name = "acGroup_title_jyzdy", name_GE = "acGroup_title_jyzdy"},
        hwlk={key = "hwlk", icon = "acHwlkIcon.png", name = "", name_GE=""},
        fyjh={key = "fyjh", icon = "acGroup_icon_fyjh.png", name = "activity_fyjh_title", name_GE = "activity_fyjh_title"},
        fknd={key = "fknd", icon = "ac_fknd_icon.png", name = "acFknd_title", name_GE="acFknd_title"},
        zhp={key = "zhp", icon = "acGroup_icon_zhp.png", name = "ac_zhpV1_tab1", name_GE = "activity_zhp_title"},
        fmhd={key = "fmhd", icon = "acGroup_icon_fmhd.png", name = "activity_fmhd_title", name_GE="activity_fmhd_title"},
        fmhd2={key = "hwlk", cion = "", name = "", name_GE=""},
        relic={key = "relic", icon = "relic_btnGame.png", name = "relic_game_title", name_GE = "relic_game_title", isAc = false},
        otherAc={key = "otherAc", icon = "main_ui_activity.png", name = "relic_getWay_otherAc", name_GE = "relic_getWay_otherAc"},
        qmngy={key = "qmngy", icon = "acGroup_icon_qmngy.png", name = "acGroup_title_qmngy_2", name_GE="acGroup_title_qmngy_3"},
        hdsg={key = "hdsg", icon = "acGroup_icon_hdsg.png", name = "activity_hdsg_title_v2", name_GE = "activity_hdsg_title_v2"},
        zjdmx={key = "zjdmx", icon = "acGroup_icon_zjdmx.png", name = "activity_zjdmx_title", name_GE="activity_zjdmx_title"},
        slht={key = "slht", icon = "acGroup_icon_activeTask.png", name = "ac_slht_tab2", name_GE="ac_slht_tab2"},
    }

    --临时判断
    if type(G_isGermony) == "function" and G_isGermony() == true and self.showData.zhp and self.showData.zhp.name_GE then
        self.showData.zhp.name = self.showData.zhp.name_GE
    end
    
    self.acType = self.dataTb.acType
    self.wayTb = self.dataTb.wayTb
    self.nomarlCellPic = self.dataTb.nomarlCellPic
    self:initActiveData()
end

function acFhjtbGetDiceSD:initActiveData()
    local isShow = true
    if self.acType then
        local acVo = activityVoApi:getActivityVo(self.acType)
        if acVo and activityVoApi:isStart(acVo) == true then
        else
            isShow = false
        end
    end

    local tvX = self.dialogWidth/2-self.tvW/2
    if isShow == true then
        local function tvCallBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(tvCallBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvW, self.bgSize.height - 50 - 20),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.tv:setPosition(ccp(tvX,20))
        self.bgLayer:addChild(self.tv,5)
    end

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.bgSize.height - 50), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, 20), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})

end

function acFhjtbGetDiceSD:eventHandler(handler,fn,idx,cel)
    local cellH = 130
    if fn=="numberOfCellsInTableView" then
        return #self.wayTb
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.tvW, cellH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local key = self.wayTb[idx + 1]

        -- 携友共进特惠礼包 特殊逻辑处理
        if key == "mmmy" or key == "dailyGift" or key == "txGift" or key == "jjjgGift" or key == "ddpGold" or key == "xpgglGold" or key == "gift" or key=="lmzj" or key=="hwlk" or key=="fknd" or key=="fmhd2" or key == "slhtGift" then
            self:addDailyGiftCell(cell,cellH,key)
            return cell
        end
        if key == "jhzz" then
            self:addUseItemCell(cell,cellH,key)
            return cell
        end
        local showData = self.showData[key]
        local function bgTouch()
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                local acKey = showData.key
                if showData.key == "dbzb_1" or showData.key == "dbzb_2" then
                    acKey = "dbzb"
                end
                if key=="lmzj2" then
                    acKey="lmzj"
                end
                local acVo = activityVoApi:getActivityVo(acKey)

                if (showData.isAc and showData.isAc == false and showData.switch and showData.switch == 0) or (showData.isAc == nil and activityVoApi:checkActivityEffective(acKey) == false) then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),30)
                    return
                end
                if (showData.isAc and showData.isAc == false and showData.lvLimit and playerVoApi:getPlayerLevel() < showData.lvLimit) or (showData.isAc == nil and acVo and acVo.acCfg and acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() < acVo.acCfg.levelLimit) then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("equip_explore_unlock",{acVo.acCfg.levelLimit}),30)
                    return
                end

                self:goToFunc(key,showData.name)
            end
        end
        
        local bkg
        if self.nomarlCellPic ~= true then
            -- bkg = LuaCCSprite:createWithSpriteFrameName("ac_jszlg_get_cell.png", bgTouch)
            bkg = LuaCCSprite:createWithSpriteFrameName("acZHP_getCell2.png", bgTouch)
        else
            bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg.png",CCRect(9,9,2,2),bgTouch)
            bkg:setContentSize(CCSizeMake(self.tvW-10,cellH-10))
        end
        bkg:setPosition(ccp(self.tvW/2, cellH/2))
        bkg:setAnchorPoint(ccp(0.5, 0.5))
        bkg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        cell:addChild(bkg, 2)

        if showData.iconBg then
            local acIconBg = G_addSp(bkg, ccp(90, G_getH(bkg)/2), showData.iconBg, {anchorCcp=ccp(0.5,0.5)})
        end

        -- 图标和名字
        local picname = showData.icon
        local title = showData.name
        if key == "qmngy" and acQmngyVoApi and acQmngyVoApi.getVersion then
            local ver = tonumber(acQmngyVoApi:getVersion())
            if ver == 2 then
                picname = "acGroup_icon_2024_qmj.png"
                title = "acGroup_title_qmngy_2"
            elseif ver == 3 then
                picname = "acGroup_icon_2024_fhjtb.png"
                title = "acGroup_title_qmngy_3"
            else
                picname = "acGroup_icon_qmngy.png"
                title = "activity_qmngy_title"
            end
        end

        if title == nil then
            local acKey = key
            if key == "dbzb_1" or key == "dbzb_2" then
                acKey = "dbzb"
            end
            if key=="lmzj2" then
                acKey="lmzj"
            end
            title = zdyhdzVoApi:getAcNameByKey(acKey)
        end

        local acIcon = G_addSp(bkg, ccp(94, G_getH(bkg)/2), picname, {anchorCcp=ccp(0.5,0.5)})
        if self.nomarlCellPic ~= true then
            acIcon:setScale((G_getH(bkg) + 20)/G_getH(acIcon)*0.8)
        else
            acIcon:setScale(0.9)
        end

        local namelb = G_addWrapLb(bkg, ccp(170, 60), getlocal(title), G_getLS(26,20), 280, {fColor=ccc3(244, 237, 154), lbType="left",anchorCcp=ccp(0,0.5)})

        -- 前往图标
        G_addSp(bkg, ccp(490, 60), "newUI_goto.png", {anchorCcp=ccp(0.5,0.5),scale=1.3})

        -- 开启时间
        local timestr = self:getAcTime(self.wayTb[idx +1])
        local timelb = G_addWrapLb(bkg, ccp(170, 20), getlocal(timestr), G_getLS(22,18), 350, {lbType="left",anchorCcp=ccp(0,0.5)}) 
         
        if self.nomarlCellPic then
            if acIcon:getContentSize().height > 100 then
                acIcon:setScale(100/G_getH(acIcon))
            end
            namelb:setPositionY(bkg:getContentSize().height*3/4)
            timelb:setPositionY(bkg:getContentSize().height/4)
        end 
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acFhjtbGetDiceSD:addDailyGiftCell(cell,cellH,key)
    local acApi = acXygjVoApi
    if key == "dailyGift" then
        acApi = acXygjVoApi
    elseif key ==  "txGift" then   --儿童节探宝
        acApi = acEtjtbVoApi
    elseif key == "jjjgGift" and (self.acType == "jjjg") then
        local vo,voapi = activityVoApi2:getAcData(self.acType)
        acApi = voapi
    elseif (key == "ddpGold" and self.acType == "ddp") then
        acApi = acDdpVoApi
    elseif (key == "xpgglGold" and self.acType == "xpggl") then
        acApi = acXpgglVoApi
    elseif key == "gift" and (self.acType == "xyc") then
        local vo,voapi = activityVoApi2:getAcData(self.acType)
        acApi = voapi
    elseif key=="lmzj" and acLmzjVoApi and acLmzjVoApi:getDailyGiftProp() then
        acApi = acLmzjVoApi
    elseif key=="hwlk" then
        acApi = acHwlkVoApi
    elseif key=="fknd" then
        acApi = acFkndVoApi
    elseif key=="fmhd" or key=="fmhd2" then
        acApi = acLoggingVoApi
    elseif key=="mmmy" then
        acApi = acMmmyVoApi
    elseif key=="slhtGift" then
        acApi = acSlhtVoApi
    else
        return true
    end
    local bkg = G_addSp_noTouch(cell, ccp(self.tvW/2, cellH/2), "acXygj_getActiveBg.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    local titleBg = G_addSp_noTouch(bkg, ccp(3,G_getH(bkg)-3), "acXygj_getActiveTitleBg.png", {anchorCcp=ccp(0,1), childNum=1})
    local leftNum, maxNum = acApi:getDailyGiftLeftNum()
    local titleLb
    if key=="fknd" then
        titleLb = G_addLb(titleBg,ccp(15,G_getH(titleBg)/2),getlocal("acFknd_buyTips",{leftNum, maxNum}),G_getLS(20,16),{fColor=ccc3(244, 237, 154),anchorCcp=ccp(0,0.5),childNum=1})
    elseif (key == "ddpGold" and self.acType == "ddp") then
        local cfg = acApi:getAcCfg("discount")
        titleLb = G_addLb(titleBg,ccp(15,G_getH(titleBg)/2),getlocal("acXygj_dailyGift1",{leftNum, maxNum, cfg[1], cfg[2]*100}),G_getLS(20,16),{fColor=ccc3(244, 237, 154),anchorCcp=ccp(0,0.5),childNum=1})
    else
        titleLb = G_addLb(titleBg,ccp(15,G_getH(titleBg)/2),getlocal("acXygj_dailyGift",{leftNum, maxNum}),G_getLS(20,16),{fColor=ccc3(244, 237, 154),anchorCcp=ccp(0,0.5),childNum=1})
    end
    local rewardItem = acApi:getDailyGiftProp()
    local icon= G_addItem(bkg, self.layerNum, ccp(20,50), 80, rewardItem, {scale = 1, touchNum=3, isShowNum=true, anchorCcp=ccp(0,0.5)})
    local costGems = acApi:getDailyGiftCostGems()
    
    local function buyHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        leftNum, maxNum = acApi:getDailyGiftLeftNum()
        if leftNum <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acXygj_dailyGiftPrompt1"),28)
            do return end
        end
        local function sureToBuy(selectNum)
            local needGem=costGems*selectNum-playerVoApi:getGems()
            if needGem > 0 then
                GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,costGems*selectNum)
                do return end
            else
                local function requestCallBack()
                    -- if titleLb and G_isNull(titleLb) == false then
                    --     leftNum, maxNum = acApi:getDailyGiftLeftNum()
                    --     titleLb:setString(getlocal("acXygj_dailyGift",{leftNum, maxNum}))
                    -- end
                    local rewardTb = {}
                    local newItem = G_clone(rewardItem)
                    newItem.num = newItem.num * selectNum
                    table.insert(rewardTb, newItem)
                    G_showRewardTip(rewardTb)
                    playerVoApi:setGems(playerVoApi:getGems()-costGems*selectNum)

                    if(self.tv and tolua.cast(self.tv, "LuaCCTableView"))then
                        self.tv:reloadData()
                    end
                    if self.buyCallFun then
                        self.buyCallFun()
                    end
                end
                acApi:requestDailyGiftBuy(requestCallBack,selectNum)
            end
        end
        local params = {} -- newSmall的基础参数
        params.layerNum = self.layerNum + 1
        params.titleStr = " "
        params.width = 540
        params.height = 500
        params.jpgBg = true

        params.dataTb = {} -- newSmall的特殊处理参数
        params.dataTb.selectCallBack = sureToBuy
        params.dataTb.item = rewardItem
        params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
        params.dataTb.selectMax = leftNum
        if acApi.getDGMaxBuyNum then
            params.dataTb.selectMax = acApi:getDGMaxBuyNum()
        end
        params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
        params.dataTb.costItem = { pic = "IconGold.png", num = costGems}
        G_showSelectNumNewSD(params)
    end
    local btnItem = G_addBtn(bkg, self.layerNum, ccp(0,0), getlocal("buy"), "newUI_btn4.png", "newUI_btn4.png", buyHandler, {anchorCcp=ccp(0,0),touchNum=3,childNum=1})
    btnItem:setAnchorPoint(ccp(1,0))
    btnItem:setPosition(G_getW(bkg)-10,5)

    local costItemSp = G_addSp_noTouch(btnItem, ccp(G_getW(btnItem)/2-5,G_getH(btnItem)+15), "IconGold.png", {anchorCcp=ccp(1,0.5), childNum=1})
    local costPropNumLb = G_addLb(btnItem, ccp(G_getW(btnItem)/2,G_getPy(costItemSp)), costGems, G_t5, {anchorCcp=ccp(0,0.5), childNum=1})
end

function acFhjtbGetDiceSD:addUseItemCell(cell,cellH,key)
    local bkg = G_addSp_noTouch(cell, ccp(self.tvW/2, cellH/2), "acXygj_getActiveBg.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    local rewardItem = acJhzzVoApi:getDailyGiftProp()
    local icon= G_addItem(bkg, self.layerNum, ccp(20,cellH/2), 80, rewardItem, {scale = 1, touchNum=3, isShowNum=false, anchorCcp=ccp(0,0.5)})
    local name = G_addWrapLb(icon, ccp(G_getW(icon) + 10, G_getH(icon) - 20), rewardItem.name, G_getLS(20,16), 290, {lbType="left",anchorCcp=ccp(0,0.5)}) 
    local desc = G_addWrapLb(icon, ccp(G_getW(icon) + 10, 30), getlocal(rewardItem.desc), G_getLS(20,16), 290, {lbType="left",anchorCcp=ccp(0,0.5)}) 
    local proNum = acJhzzVoApi:getProNum(rewardItem.key)
    G_addLb(icon, ccp(G_getW(icon) - 5, 0), "x" .. proNum, G_getLS(22,20), {anchorCcp=ccp(1,0),childNum=1})
    
    local function buyHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function requestCallBack()
            self.tv:reloadData()
            G_showTipsDialog(getlocal("ac_jhzz_use_item_tips"))
        end
        acJhzzVoApi:requestUseItem(1,requestCallBack)
    end

    local btnItem = G_addBtn(bkg, self.layerNum, ccp(0,0), getlocal("ac_jhzz_use_item"), "newUI_btn4.png", "newUI_btn4.png", buyHandler, {anchorCcp=ccp(1,0.5),touchNum=3,childNum=1})
    btnItem:setAnchorPoint(ccp(1,0.5))
    btnItem:setPosition(G_getW(bkg)-15,cellH/2)
    if proNum <= 0 then
        btnItem:setEnabled(false)
    end
end

-- 活动时间
function acFhjtbGetDiceSD:getAcTime(key)
    local acData = self.showData[key]
    if acData.isAc == false then
        if acData.switch then
            if acData.switch == 1 then
                return getlocal("building_auto_upgrade_on")
            else
                return getlocal("not_open")
            end
        else
            return getlocal("building_auto_upgrade_on")
        end
    else
        local acKey = key
        if key== "dbzb_1" or key == "dbzb_2" then
            acKey = "dbzb"
        end
        if key=="lmzj2" then
            acKey="lmzj"
        end
        local acVo = activityVoApi:getActivityVo(acKey)
        if acVo == nil then
            return getlocal("not_open")
        else
            return activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
        end
    end
end

-- 界面跳转
function acFhjtbGetDiceSD:goToFunc(key,title)
    self:close()
    if self.gotoFun and key=="dbzb_1" or key=="dbzb_2" then
        self.gotoFun(key=="dbzb_1" and 0 or 1)
        do return end
    end

    if key == "lzjs" then
        if self.dataTb.lzjsCallFunc then
            self.dataTb.lzjsCallFunc()
            do return end
        end
    end

    G_closeAllCommonDialog()
    G_closeAllSmallDialog()
    local layerNum = self.layerNum
    local closeCallFunc = function()
        
    end
    layerNum = math.min(layerNum, 5)


    local showData = self.showData[key]
    local title = showData.name
    if key == "qmngy" and acQmngyVoApi and acQmngyVoApi.getVersion then
        local ver = tonumber(acQmngyVoApi:getVersion())
        if ver == 2 then
            title = "acGroup_title_qmngy_2"
        elseif ver == 3 then
            title = "acGroup_title_qmngy_3"
        else
            title = "activity_qmngy_title"
        end
    end
    if title == nil then
        local acKey = key
        if key == "dbzb_1" or key == "dbzb_2" then
            acKey = "dbzb"
        end
        if key=="lmzj2" then
            acKey="lmzj"
        end
        title = zdyhdzVoApi:getAcNameByKey(acKey)
    end


    if key == "tjlb" then
        mainUiQuickBtn:showDailyHappy("tjlb")
    elseif key == "tthq" then
        require("luascript/script/game/gamemodel/activity/acTthqVoApi")
        acTthqVoApi:showDialog(layerNum+1,closeCallFunc,title)
    elseif key == "activeTask" then
        require("luascript/script/game/gamemodel/activity/acActiveTaskVoApi")
        acActiveTaskVoApi:showDialog(layerNum+1,closeCallFunc,title)
    elseif key == "xsnd" then
        require("luascript/script/game/gamemodel/activity/acXsndVoApi")
        acXsndVoApi:showDialog(layerNum,closeCallFunc,title)
    elseif key == "qghd" then
        require("luascript/script/game/gamemodel/activity/acQghdVoApi")
        acQghdVoApi:showMainDialog(layerNum+1,closeCallFunc)
    elseif key == "zzjx2" then
        require("luascript/script/game/gamemodel/activity/acZzjx2VoApi")
        acZzjx2VoApi:showDialog(layerNum+1,closeCallFunc,title)
    elseif key == "yxjd" then
        require("luascript/script/game/gamemodel/activity/acYxjdVoApi")
        acYjxdVoApi:showDialog(layerNum+1,closeCallFunc,title)
    elseif key == "hby" then
        require("luascript/script/game/gamemodel/activity/acHbyVoApi")
        acHbyVoApi:showMainDialog(layerNum+1,closeCallFunc)
    elseif key == "dailyTask" then
        G_goToDialog("rdt",3,true)
    elseif key == "lzjs" then
        require("luascript/script/game/gamemodel/activity/acLzjsVoApi")
        acLzjsVoApi:showDialog(layerNum+1, closeCallFunc,title)
    elseif key == "vipShop" then
        require("luascript/script/game/gamemodel/supplyShop/supplyShopVoApi")
        supplyShopVoApi:showMainDialog(layerNum+1, 2)
    elseif key == "fhjtb" then
        require("luascript/script/game/gamemodel/activity/acFhjtbVoApi")
        acFhjtbVoApi:showDialog(layerNum+1,closeCallFunc,title)
    elseif key == "rcxl3" then
        require("luascript/script/game/gamemodel/activity/acRcxl3VoApi")
        require("luascript/script/game/scene/gamedialog/activityAndNote/acRcxl3Dialog")
        local openDialog=acRcxl3Dialog:new()
        local tabTb ={getlocal('ac_rcxl3_tab1'),getlocal('ac_rcxl3_tab2')}
		local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal("activity_rcxl3_title"), true, layerNum);
        sceneGame:addChild(vd,layerNum + 1)
    elseif key == "jszlg" then
        require("luascript/script/game/gamemodel/activity/acJszlgVoApi")
        acJszlgVoApi:showDialog(layerNum,closeCallFunc,title)
    elseif key == "zhp" then
        require("luascript/script/game/gamemodel/activity/acZhpVoApi")
        acZhpVoApi:showDialog(layerNum,closeCallFunc,title)
    elseif key == "nqct" then
        require("luascript/script/game/gamemodel/activity/acNqctVoApi")
        acNqctVoApi:showDialog(layerNum,closeCallFunc,title)
    elseif key == "jntt" then
        require("luascript/script/game/gamemodel/activity/acJnttVoApi")
        acJnttVoApi:showDialog(layerNum,closeCallFunc,title)
    elseif key == "sznczfl" then
        require("luascript/script/game/gamemodel/activity/acSznczflVoApi")
        acSznczflVoApi:showDialogFullSrc(layerNum)
    elseif key == "hhjs" then
        require("luascript/script/game/gamemodel/activity/acHhjsVoApi")
        acHhjsVoApi:main(layerNum,closeCallFunc,title)
    elseif key == "bbw" then
        require("luascript/script/game/gamemodel/activity/acBbwVoApi")
        acBbwVoApi:showDialog(layerNum)
    elseif key == "yjxd" then
        require("luascript/script/game/gamemodel/activity/acYjxdVoApi")
        acYjxdVoApi:showMainDialog(layerNum+1,closeCallFunc,title)
    elseif key == "activeShop" then
        require("luascript/script/game/gamemodel/activity/acActiveShopVoApi")
        acActiveShopVoApi:showDialog(layerNum,closeCallFunc,nil,nil,title)
    elseif key == "hhjj" then
        require("luascript/script/game/gamemodel/activity/acHhjjVoApi")
        acHhjjVoApi:showDialog(layerNum)
    elseif key == "xrdz" then
        require("luascript/script/game/gamemodel/activity/acXrdzVoApi")
        acXrdzVoApi:showMainDialog(layerNum,closeCallFunc,title)
    elseif key == "fqdzz" then
        require("luascript/script/game/gamemodel/activity/acFqdzzVoApi")
        acFqdzzVoApi:showDialog(layerNum,closeCallFunc,title)
    elseif key == "hglx" then
        if base.hglx==1 then
            require("luascript/script/game/scene/gamedialog/activityAndNote/acHglxDialog")
            acHglxDialog:showDialog(layerNum+1)
        else
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_hglx_unOpen"), 30)
        end
    elseif key == "etjtb" then
        require("luascript/script/game/gamemodel/activity/acEtjtbVoApi")
        acEtjtbVoApi:showDialog(layerNum,closeCallFunc,title)
    elseif key == "kxz" then
        crazytankVoApi:showMainDialog(layerNum)
    elseif key == "allianceDinner" then
        acAllianceDinnerVoApi:showDialog(layerNum + 1, closeCallFunc)
    elseif key == "ylbd" then
        require("luascript/script/game/gamemodel/activity/acYlbdVoApi")
        acYlbdVoApi:showDialog(layerNum + 1, closeCallFunc, title)
    elseif key == "ycy" then
        acYcyVoApi:showDialog(layerNum+1,closeCallFunc)
    elseif key == "dbzb" and acDbzbVoApi then
        acDbzbVoApi:showDialog(layerNum+1,closeCallFunc, title)
    elseif key == "lhljBox" and acLhljBoxVoApi then
        acLhljBoxVoApi:main(layerNum+1)
    elseif key == "lmzj" and acLmzjVoApi then
        self:close()
    elseif key == "lmzj2" and acLmzjVoApi then
       acLmzjVoApi:showDialog(layerNum+1)
    elseif key == "gjwf" and tankAdventureVoApi then
        tankAdventureVoApi:main(layerNum+1, closeCallFunc)
    elseif key == "relic" and relicVoApi then
        relicVoApi:showGameDialog(layerNum+1)
    elseif key == "zjdmx" and zjdmxVoApi then
        zjdmxVoApi:showDialog(layerNum+1)
    elseif key == "slht" then
        acSlhtVoApi:main(layerNum+1, 1)
    else
        local acVo, acVoApi = activityVoApi2:getAcData(key)
        if acVoApi and acVoApi.showDialog then
            acVoApi:showDialog(layerNum+1, closeCallFunc, title)
        end
    end
end
