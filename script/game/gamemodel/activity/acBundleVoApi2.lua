acBundleVoApi2={
    data = {
        {key = "activeShop", name = "ac_activeShop_title", icon = "acGroupTen_activeShop.png", iconPosIdx = 1}, -- 活跃商店
        {key = "tjlb", iconPosIdx = 2,name = "ac_group_fq20240802_btn8", icon = "acGroupTen_tjlb.png", isAc = false, switch = base.tjlb},  -- 珍宝箱
        {key = "zzjx2", name = "activity_zzjx2_title_v18", icon = "acGroupTen_zzjx2.png", iconPosIdx = 3}, -- 至臻精选2
        {key = "hhjj", name = "activity_hhjj_title_v5", icon = "acGroupTen_hhjj.png", iconPosIdx=4}, -- 航海基金
        {key = "tthq", name = "ac_tthq2_title", icon = "acGroupTen_tthq.png", iconPosIdx = 5}, -- 七日登陆
        {key = "sznczfl", name = "ac_sznczfl_title_v8", icon = "acGroupTen_sznczfl.png", iconPosIdx = 6}, -- 充值返利
        {key = "wwyf", name = "activity_wwyf_title", icon = "acGroupTen_wwyf.png", iconPosIdx = 7},--心路历程
        {key = "xsnd", name = "activity_xsnd_title_v45", icon = "acGroupTen_xsnd.png", iconPosIdx = 8}, -- 小试牛刀
        {key = "activeTask", name = "ac_activeTask_title", icon = "acGroupTen_activeTask.png", iconPosIdx = 9}, -- 活跃任务
        {key = "lhljBox", name = "activity_lhljBox_title", icon = "acGroupTen_lhljBox.png", iconPosIdx = 10}, -- 联合利剑
    },

    data_DE = {
        {key = "activeShop", name = "ac_activeShop_title", icon = "acGroupTen_activeShop.png", iconPosIdx = 1}, -- 活跃商店
        {key = "tjlb", iconPosIdx = 2,name = "ac_group_fq20240802_btn8", icon = "acGroupTen_tjlb.png", isAc = false, switch = base.tjlb},  -- 珍宝箱
        {key = "zzjx2", name = "activity_zzjx2_title_v18", icon = "acGroupTen_zzjx2.png", iconPosIdx = 3}, -- 至臻精选2
        {key = "hhjj", name = "activity_hhjj_title_v5", icon = "acGroupTen_hhjj.png", iconPosIdx=4}, -- 航海基金
        {key = "tthq", name = "ac_tthq2_title", icon = "acGroupTen_tthq.png", iconPosIdx = 5}, -- 七日登陆
        {key = "sznczfl", name = "ac_sznczfl_title_v8", icon = "acGroupTen_sznczfl.png", iconPosIdx = 6}, -- 充值返利
        {key = "wwyf", name = "activity_wwyf_title", icon = "acGroupTen_wwyf.png", iconPosIdx = 7},--心路历程
        {key = "xsnd", name = "activity_xsnd_title_v45", icon = "acGroupTen_xsnd.png", iconPosIdx = 8}, -- 小试牛刀
        {key = "activeTask", name = "ac_activeTask_title", icon = "acGroupTen_activeTask.png", iconPosIdx = 9}, -- 活跃任务
        {key = "lhljBox", name = "activity_lhljBox_title", icon = "acGroupTen_lhljBox.png", iconPosIdx = 10}, -- 联合利剑
    },
    
    iconPosTb = {
        {
            ccp(98, G_SH-1136+570),-- 活跃商店
            ccp(509, G_SH-(G_isIphone5() and 807 or 888)),-- 珍宝箱
            ccp(150, G_SH-1136+(G_isIphone5() and 220 or 260)),-- 至臻精选2
            ccp(376, G_SH-1136+(G_isIphone5() and 168 or 368)),--航海基金
            ccp(146, G_SH-1136+868),-- 七日登陆
            ccp(112, G_SH-1136+460),-- 充值返利
            ccp(445, G_SH-1136+884),--心路历程
            ccp(557, G_SH-1136+(G_isIphone5() and 130 or 330)),-- 小试牛刀
            ccp(562, G_SH-1136+751),-- 活跃任务
            ccp(376, G_SH-1136+512),-- 联合利剑
        },
    },

    iconPosTb_DE = {
        {
            ccp(98, G_SH-1136+570),-- 活跃商店
            ccp(509, G_SH-(G_isIphone5() and 807 or 888)),-- 珍宝箱
            ccp(150, G_SH-1136+(G_isIphone5() and 220 or 260)),-- 至臻精选2
            ccp(376, G_SH-1136+(G_isIphone5() and 168 or 368)),--航海基金
            ccp(146, G_SH-1136+868),-- 七日登陆
            ccp(112, G_SH-1136+460),-- 充值返利
            ccp(445, G_SH-1136+884),--心路历程
            ccp(557, G_SH-1136+(G_isIphone5() and 130 or 330)),-- 小试牛刀
            ccp(562, G_SH-1136+751),-- 活跃任务
            ccp(376, G_SH-1136+512),-- 联合利剑
        },
    },
}

function acBundleVoApi2:enterIconFun(cellData,closeCallFunc,acVo,voApi,layerNum)
    if (cellData.isAc and cellData.isAc == false and cellData.switch == 0) or (cellData.isAc == nil and activityVoApi:checkActivityEffective(cellData.key) == false) then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),30)
        return
    end
    if (cellData.isAc and cellData.isAc == false and playerVoApi:getPlayerLevel() < cellData.lvLimit) or (cellData.isAc == nil and acVo and acVo.acCfg and acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() < acVo.acCfg.levelLimit) then
        if cellData.key == "tjlb" then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("equip_explore_unlock",{cellData.lvLimit}),30)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("equip_explore_unlock",{acVo.acCfg.levelLimit}),30)
        end
        return
    end
    if cellData.key == "wyhd" then
        if cellData.page == 1 then
            acWyhdVoApi:showDialog1(layerNum+1, closeCallFunc)
        elseif cellData.page == 2 then
            acWyhdVoApi:showDialog2(layerNum+1, closeCallFunc)
        end
    elseif cellData.key == "wyjz" then
        acWyjzVoApi:showDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "xsnd" then
        acXsndVoApi:showDialog(layerNum+1, closeCallFunc, cellData.name)
    elseif cellData.key == "zzjx2" then
        acZzjx2VoApi:showDialog(layerNum+1, closeCallFunc, cellData.name)
    elseif cellData.key == "jntt" then
        acJnttVoApi:showDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "pfzm" then
        acPfzmVoApi:showDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "sznczfl" then
        acSznczflVoApi:showDialogFullSrc(layerNum+1, closeCallFunc)
    elseif cellData.key == "nqct" then
        acNqctVoApi:showDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "mrdlzx" then
        acMrdlzxVoApi:showDialog(layerNum+1, getlocal("activity_mrdlzx_title"),closeCallFunc)
    elseif cellData.key == "hdlz" then
        acHdlzVoApi:showDialog(layerNum+1,cellData.name,closeCallFunc)
    elseif cellData.key == "zsfd" then
        acZsfdVoApi:showDialog(layerNum+1,closeCallFunc)
    elseif cellData.key == "activeShop" then
        acActiveShopVoApi:showDialog(layerNum+1,closeCallFunc,nil,nil,cellData.name)
    elseif cellData.key == "activeTask" then
        acActiveTaskVoApi:showDialog(layerNum+1,closeCallFunc, cellData.name)
    elseif cellData.key == "tthq" then
        acTthqVoApi:showDialog(layerNum+1,closeCallFunc, cellData.name)
    elseif cellData.key == "ycy" then
        acYcyVoApi:showDialog(layerNum+1,closeCallFunc)
    elseif cellData.key == "wwyf" then
        acWwyfVoApi:showWwyfDialog(layerNum+1)
    elseif cellData.key == "hby" then
        acHbyVoApi:showMainDialog(layerNum + 1)
    elseif cellData.key == "qghd" then
        acQghdVoApi:showMainDialog(layerNum + 1)
    elseif cellData.key == "tjlb" then
        -- G_closeAllCommonDialog()
        print(layerNum)
        mainUiQuickBtn:showDailyHappy("tjlb",layerNum + 1)
    elseif cellData.key == "yjxd" then
        acYjxdVoApi:showMainDialog(layerNum + 1)
    elseif cellData.key == "fqdzz" then
        acFqdzzVoApi:showDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "fhjtb" then
        acFhjtbVoApi:showDialog(layerNum+1)
    elseif cellData.key == "allianceDinner" then
        acAllianceDinnerVoApi:showDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "lzjs" then
        -- 没军团
        local selfAlliance=allianceVoApi:getSelfAlliance()
        if selfAlliance == nil then -- 没军团
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_tzjw_sub1_tip3"),30)
            do return end
        end
        acLzjsVoApi:showDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "jszlg" then
        acJszlgVoApi:showDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "zhp" then
        acZhpVoApi:showDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "qyhd" then
        acQyhdVoApi:showMainDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "rjdj" then
        acRjdjVoApi:showMainDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "rjdj2" then
        acRjdj2VoApi:showMainDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "kxz" then
        crazytankVoApi:showMainDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "lhljBox" then
        acLhljBoxVoApi:main(layerNum+1, closeCallFunc)
    elseif cellData.key == "znjy" then
        acZnjyVoApi:showDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "hhjs" then
        acHhjsVoApi:main(layerNum+1)
    elseif cellData.key == "bbw" then
        acBbwVoApi:showDialog(layerNum+1)
    elseif cellData.key == "activeShop2" then
        require "luascript/script/game/gamemodel/activity/acActiveShop2VoApi"
        acActiveShop2VoApi:showDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "sjbzl" then
        require "luascript/script/game/gamemodel/activity/acSjbzlVoApi"
        acSjbzlVoApi:showDialog(layerNum+1,closeCallFunc)
    elseif cellData.key == "sjbqd" then
        require "luascript/script/game/gamemodel/activity/acSjbqdVoApi"
        acSjbqdVoApi:showDialog(layerNum+1,closeCallFunc)
    elseif cellData.key == "lhdk" then
        require "luascript/script/game/gamemodel/activity/acLhdkVoApi"
        acLhdkVoApi:showMainDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "zqjl" then
        require "luascript/script/game/gamemodel/activity/acZqjlVoApi"
        acZqjlVoApi:showDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "qsjc" then
        require "luascript/script/game/gamemodel/activity/acQsjcVoApi"
        acQsjcVoApi:showMainDialog(layerNum+1)
    elseif cellData.key == "jjjg" then
        acJjjgVoApi:showDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "etjtb" then
        acEtjtbVoApi:showDialog(layerNum+1, closeCallFunc)
    elseif cellData.key == "hllx" then
        acGoodGiftLigatureVoApi:showDialog(layerNum+1)
    elseif cellData.key == "hhjj" then
        acHhjjVoApi:showDialog(layerNum+1)
    end
end

--单个活动是否显示提示
function acBundleVoApi2:acCanReward(cellData)
    local voApi = activityVoApi:getVoApiByType(cellData.key)
    if voApi and voApi:canReward() == true then
        return true
    end
    return false
end

--主界面活动入口是否显示提示
function acBundleVoApi2:canReward()
    for k, v in pairs(self.data) do
        if self:acCanReward(v) == true then
            return true
        end
    end
    return false
end

--主界面是否显示活动入口
function acBundleVoApi2:isShow()
    if G_isGangTai() then
        return false
    end
    if G_isUS() == true then
        return false
    end
    for k, v in pairs(self.data) do
        local acVo = activityVoApi:getActivityVo(v.key)
        if acVo and activityVoApi:checkActivityEffective(v.key) then  --两个活动组代码同时存在特殊处理
            if v.key == "lhljBox" then
                return true
            end
        end
    end
    return false
end

function acBundleVoApi2:getAcDataAndPosTb(type)
    if G_isZhCNorZhTW() == true then
        return self.data,self.iconPosTb[type]
    else
        return self.data_DE,self.iconPosTb_DE[type]
    end
end

-- 获取某功能||活动的title、图标
function acBundleVoApi2:getTitleAndIcon(funcKey)
    local realData = self:getAcDataAndPosTb(1)
    local titleStr, iconStr
    for k, v in pairs(realData) do
        if v.key == funcKey then
            titleStr = getlocal(v.name)
            iconStr = v.icon
            do break end
        end
    end

    return titleStr, iconStr
end