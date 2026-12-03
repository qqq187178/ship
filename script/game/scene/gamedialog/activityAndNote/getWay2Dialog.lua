-- 活动复活节探宝 前往获取骰子的弹板
getWay2Dialog=newSmallDialog:new()

function getWay2Dialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    self.bkg = "wroldCup_window.png"

    G_ap("public/acXwtb/acXwtb2")
    G_ap("public/acFhjtb/acFhjtbImages")
    G_ap("public/daily_task_image_2016")
    G_ap("public/acGroupImages/acGroup_FH2022")
    -- G_ap("public/acGroupImages/acGroup_JSZLG")
    G_ap("public/acGroupImages/acGroup_ZHP")
    G_ap("public/acGroupImages/acGroup_GQ2022")
    G_ap("public/acWorldCup22/board")
	return nc
end

function getWay2Dialog:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)

    -- wType : 1为常驻功能, 没有则是活动
    self.showData = {
        -- xsnd={key = "xsnd", name = "activity_xsnd_title_v18", name_GE="activity_xsnd_title_v18", icon = "ac_zhpEnter_xsnd.png"},
        -- tthq={key = "tthq", name = "ac_tthq2_title", icon = "ac_zhpEnter_tthq.png"},
        -- tjlb={key = "tjlb", name = "activity_tjlb_title", icon = "ac_zhpEnter_tjlb.png",isAc = false, switch = base.tjlb, lvLimit = 20},
        activeTask={key = "activeTask", name = "ac_activeTask_title", name_GE="ac_activeTask_title", icon = "ac_zhpEnter_task.png"},
        -- zzjx2={key = "zzjx2", name = "activity_zzjx2_title_v16", icon = "ac_zhpEnter_zzjx2.png"},
        qghd={key = "qghd", name = "ac_qghd_title", icon = "ac_2022GQ_qghd.png"},
        -- yjxd={key = "yjxd", name = "activity_yjxd_title", icon = "ac_sp22_yjxd.png"},
        hby={key = "hby", name = "ac_hby_title", icon = "ac_zhpEnter_hby.png"},
        jszlg={key = "jszlg", name = "activity_jszlg_title", icon = "ac_jszlgEnter_jszlg.png"},
        dailyTask={key = "dailyTask", name = "dailyTaskPage", icon = "daily_active_box_5.png", iconBg = "blueBg.png", isAc=false,}, -- 日常任务
        lzjs={key = "lzjs", name = "activity_lzjs_title", name_GE="activity_lzjsv2_title", icon = "ac_2022FH_hby.png"}, -- 龙舟竞赛
        vipShop={key = "vipShop", name = "vipShop2_title", name_GE="vipShop2_title", icon = "vipshop2_enterIcon.png",isAc=false}, -- 龙舟竞赛
        fhjtb={key = "fhjtb", name = "activity_fhjtb_title", name_GE = "activity_fhjtb_title", icon = "ac_2022FH_fhjtb.png"},
        rcxl3={key = "rcxl3", name = "activity_rcxl3_title", name_GE="activity_rcxl3_title", icon = "ac_rcxl3_enter_icon.png"},
        zhp={key = "zhp", name = "activity_zhpV1_title", name_GE = "activity_zhpV2_title", icon = "ac_zhpEnter_zhp.png"},
        jntt={key="jntt",name = "activity_jntt_title_v11", name_GE = "activity_jntt_title_v11", icon= "ac_2022GQ_jntt.png"},
        nqct={key="nqct",name = "activity_nqct_title", name_GE = "activity_nqct_title", icon="ac_2022GQ_nqct.png"},
        sznczfl={key="sznczfl",name = "ac_sznczfl_title_v8", name_GE = "ac_sznczfl_title_v8", icon="ac_2022GQ_sznczfl.png"},
        hhjs={key="hhjs",name = "activity_hhjs_title",name_GE = "activity_hhjs_title", icon = "ac_2022GQ_hhjs.png"},
        tthq={key="tthq",name = "ac_tthq2_title",name_GE = "ac_tthq2_title", icon = "worldCup_enter6.png"},
        zzjx2={key="zzjx2",name = "activity_zzjx2_title_v16",name_GE = "activity_zzjx2_title_v16", icon = "worldCup_enter7.png"},
        xsnd={key="xsnd",name = "activity_xsnd_title_v18",name_GE = "activity_xsnd_title_v18", icon = "worldCup_enter8.png"},
        zqjl={key="zqjl",name = "activity_zqjl_title",name_GE = "activity_zqjl_title", icon = "worldCup_enter8.png"},
        lhdk={key="lhdk",name = "activity_lhdk_title",name_GE = "activity_lhdk_title", icon = "worldCup_enter1.png"},
        qsjc={key="qsjc",name = "activity_qsjc_title",name_GE = "activity_qsjc_title", icon = "worldCup_enter2.png"},
        tjlb={key="tjlb",name = "activity_tjlb_title",name_GE = "activity_tjlb_title", icon = "worldCup_enter5.png",isAc=false},
        sjbzl={key="sjbzl",name = "activity_sjbzl_title",name_GE = "activity_sjbzl_title", icon = "worldCup_enter7.png"},
        sjbqd={key="sjbqd",name = "activity_sjbqd_title",name_GE = "activity_sjbqd_title", icon = "worldCup_enter3.png"},
        activeShop2={key="activeShop2",name = "activity_activeShop2_title",name_GE = "activity_activeShop2_title", icon = "worldCup_enter6.png"},
    }
    
    self.acType = self.dataTb.acType
    self.wayTb = self.dataTb.wayTb
    self.nomarlCellPic = self.dataTb.nomarlCellPic
    self:initActiveData()

    local nilFunc = function()
        self:close()
    end
    self.closeBtnItem:removeFromParentAndCleanup(true)
    self.closeBtnItem = G_addBtn(self.bgLayer,self.layerNum,ccp(self.bgSize.width-10,self.bgSize.height-10),"","worldCup_close2.png","worldCup_close2.png",nilFunc,{anchorCcp=ccp(1,1),touchNum=10})
end

function getWay2Dialog:initActiveData()
    local isShow = true
    -- if self.acType then
    --     local acVo = activityVoApi:getActivityVo(self.acType)
    --     if acVo and activityVoApi:isStart(acVo) == true then
    --     else
    --         isShow = false
    --     end
    -- end
    if isShow == true then
        local function tvCallBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(tvCallBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgSize.width, self.bgSize.height - 50 - 20),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.tv:setPosition(ccp(0,20))
        self.bgLayer:addChild(self.tv,5)
    end

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.bgSize.height - 50), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, 20), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})

end

function getWay2Dialog:eventHandler(handler,fn,idx,cel)
    local cellH = 130
    if fn=="numberOfCellsInTableView" then
        return #self.wayTb
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.bgSize.width, cellH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local key = self.wayTb[idx + 1]
        local showData = self.showData[key]
        local function bgTouch()
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                local acVo = activityVoApi:getActivityVo(showData.key)

                if (showData.isAc and showData.isAc == false and showData.switch and showData.switch == 0) or (showData.isAc == nil and activityVoApi:checkActivityEffective(showData.key) == false) then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),30)
                    return
                end
                if (showData.isAc and showData.isAc == false and showData.lvLimit and playerVoApi:getPlayerLevel() < showData.lvLimit) or (showData.isAc == nil and acVo and acVo.acCfg and acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() < acVo.acCfg.levelLimit) then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("equip_explore_unlock",{acVo.acCfg.levelLimit}),30)
                    return
                end

                self:goToFunc(key)
            end
        end
        
        local bkg
        -- if self.nomarlCellPic ~= true then
        --     -- bkg = LuaCCSprite:createWithSpriteFrameName("ac_jszlg_get_cell.png", bgTouch)
        --     bkg = LuaCCSprite:createWithSpriteFrameName("acZHP_getCell.png", bgTouch)
        -- else
            bkg = LuaCCScale9Sprite:createWithSpriteFrameName("worldCup_getWay.png",CCRect(9,9,2,2),bgTouch)
            bkg:setContentSize(CCSizeMake(self.bgSize.width-10,cellH-10))
        -- end
        bkg:setPosition(ccp(self.bgSize.width/2, cellH/2))
        bkg:setAnchorPoint(ccp(0.5, 0.5))
        bkg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        cell:addChild(bkg, 2)

        if showData.iconBg then
            local acIconBg = G_addSp(bkg, ccp(90, G_getH(bkg)/2), showData.iconBg, {anchorCcp=ccp(0.5,0.5)})
        end

        -- 图标和名字
        local picname, title = showData.icon, showData.name
        local acVo = activityVoApi:getActivityVo(key)
        if key == "lzjs" and acLzjsVoApi then
            local appear = acLzjsVoApi:getAppear()
            if appear == 2 then
                title = showData.name_GE
            end
        elseif (key == "xsnd" or key == "zhp" or key == "activeTask") and G_isGermony() == true and showData.name_GE then -- 同时会上国内和国外两个版本的情况
            title = showData.name_GE
        end
        local acIcon = G_addSp(bkg, ccp(94, G_getH(bkg)/2), picname, {anchorCcp=ccp(0.5,0.5)})
        if self.nomarlCellPic ~= true then
            acIcon:setScale((G_getH(bkg) + 20)/G_getH(acIcon))
            acIcon:setScale(0.9)
        else
            acIcon:setScale(0.9)
        end

        local namelb = G_addWrapLb(bkg, ccp(170, 60), getlocal(title), G_getLS(26,22), 200, {fColor=ccc3(244, 237, 154), lbType="left",anchorCcp=ccp(0,0.5)})

        -- 前往图标
        G_addSp(bkg, ccp(490, 60), "worldCup_jt.png", {anchorCcp=ccp(0.5,0.5),scale=1.3})

        -- 开启时间
        local timestr = self:getAcTime(self.wayTb[idx +1])
        local timelb = G_addWrapLb(bkg, ccp(170, 20), timestr, G_getLS(22,18), 350, {lbType="left",anchorCcp=ccp(0,0.5)}) 
         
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

-- 活动时间
function getWay2Dialog:getAcTime(key)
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
        local acVo = activityVoApi:getActivityVo(key)
        if acVo == nil then
            return getlocal("not_open")
        else
            return activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
        end
    end
end

-- 界面跳转
function getWay2Dialog:goToFunc(key)
    self:close()
    if key == "lzjs" then
        if self.dataTb.lzjsCallFunc then
            self.dataTb.lzjsCallFunc()
            do return end
        end
    end

    G_closeAllCommonDialog()
    local layerNum = self.layerNum
    local closeCallFunc = function()
        
    end
    layerNum = math.min(layerNum, 5)

    if key == "tjlb" then
        mainUiQuickBtn:showDailyHappy("tjlb")
    elseif key == "tthq" then
        require("luascript/script/game/gamemodel/activity/acTthqVoApi")
        acTthqVoApi:showDialog(layerNum+1,closeCallFunc)
    elseif key == "activeTask" then
        require("luascript/script/game/gamemodel/activity/acActiveTaskVoApi")
        acActiveTaskVoApi:showDialog(layerNum+1,closeCallFunc)
    elseif key == "xsnd" then
        require("luascript/script/game/gamemodel/activity/acXsndVoApi")
        acXsndVoApi:showDialog(layerNum,closeCallFunc)
    elseif key == "qghd" then
        require("luascript/script/game/gamemodel/activity/acQghdVoApi")
        acQghdVoApi:showMainDialog(layerNum+1,closeCallFunc)
    elseif key == "zzjx2" then
        require("luascript/script/game/gamemodel/activity/acZzjx2VoApi")
        acZzjx2VoApi:showDialog(layerNum+1,closeCallFunc)
    elseif key == "yxjd" then
        require("luascript/script/game/gamemodel/activity/acYxjdVoApi")
        acYjxdVoApi:showDialog(layerNum+1,closeCallFunc)
    elseif key == "hby" then
        require("luascript/script/game/gamemodel/activity/acHbyVoApi")
        acHbyVoApi:showMainDialog(layerNum+1,closeCallFunc)
    elseif key == "dailyTask" then
        G_goToDialog("rdt",3,true)
    elseif key == "lzjs" then
        require("luascript/script/game/gamemodel/activity/acLzjsVoApi")
        acLzjsVoApi:showDialog(layerNum+1, closeCallFunc)
    elseif key == "vipShop" then
        require("luascript/script/game/gamemodel/supplyShop/supplyShopVoApi")
        supplyShopVoApi:showMainDialog(layerNum+1, 2)
    elseif key == "fhjtb" then
        require("luascript/script/game/gamemodel/activity/acFhjtbVoApi")
        acFhjtbVoApi:showDialog(layerNum+1)
    elseif key == "rcxl3" then
        require("luascript/script/game/gamemodel/activity/acRcxl3VoApi")
        require("luascript/script/game/scene/gamedialog/activityAndNote/acRcxl3Dialog")
        local openDialog=acRcxl3Dialog:new()
        local tabTb ={getlocal('ac_rcxl3_tab1'),getlocal('ac_rcxl3_tab2')}
		local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal("activity_rcxl3_title"), true, layerNum);
        sceneGame:addChild(vd,layerNum + 1)
    elseif key == "jszlg" then
        require("luascript/script/game/gamemodel/activity/acJszlgVoApi")
        acJszlgVoApi:showDialog(layerNum)
    elseif key == "zhp" then
        require("luascript/script/game/gamemodel/activity/acZhpVoApi")
        acZhpVoApi:showDialog(layerNum)
    elseif key == "nqct" then
        require("luascript/script/game/gamemodel/activity/acNqctVoApi")
        acNqctVoApi:showDialog(layerNum)
    elseif key == "jntt" then
        require("luascript/script/game/gamemodel/activity/acJnttVoApi")
        acJnttVoApi:showDialog(layerNum)
    elseif key == "sznczfl" then
        require("luascript/script/game/gamemodel/activity/acSznczflVoApi")
        acSznczflVoApi:showDialogFullSrc(layerNum)
    elseif key == "hhjs" then
        require("luascript/script/game/gamemodel/activity/acHhjsVoApi")
        acHhjsVoApi:main(layerNum)
    elseif key == "zqjl" then
        require "luascript/script/game/gamemodel/activity/acZqjlVoApi"
        acZqjlVoApi:showDialog(layerNum)
    elseif key == "lhdk" then
        require "luascript/script/game/gamemodel/activity/acLhdkVoApi"
        acLhdkVoApi:showMainDialog(layerNum)
    elseif key == "qsjc" then
        require "luascript/script/game/gamemodel/activity/acQsjcVoApi"
        acQsjcVoApi:showMainDialog(layerNum)
    elseif key == "sjbqd" then
        require "luascript/script/game/gamemodel/activity/acSjbqdVoApi"
        acSjbqdVoApi:showDialog(layerNum)
    elseif key == "sjbzl" then
        require "luascript/script/game/gamemodel/activity/acSjbzlVoApi"
        acSjbzlVoApi:showDialog(layerNum)
    elseif key == "activeShop2" then
        require "luascript/script/game/gamemodel/activity/acActiveShop2VoApi"
        acActiveShop2VoApi:showDialog(layerNum)
    end
end

function getWay2Dialog:dispose(key)
    G_rp("public/acXwtb/acXwtb2")
    G_rp("public/acFhjtb/acFhjtbImages")
    G_rp("public/daily_task_image_2016")
    G_rp("public/acGroupImages/acGroup_FH2022")
    -- G_rp("public/acGroupImages/acGroup_JSZLG")
    G_rp("public/acGroupImages/acGroup_ZHP")
    G_rp("public/acGroupImages/acGroup_GQ2022")
    -- G_rp("public/acWorldCup22/board")

    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

end
