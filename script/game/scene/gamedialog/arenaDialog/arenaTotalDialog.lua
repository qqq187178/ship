arenaTotalDialog=commonDialog:new()

function arenaTotalDialog:new(layerNum,notCheckGuid)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    self.layerNum=layerNum
    self.notCheckGuid = notCheckGuid--关闭引导判断
    self.tipSp=nil
    self.isAddChampPlist = false
    require "luascript/script/game/newguid/accessoryGuideMgr"

    spriteController:addPlist("public/expeditionIcon.plist")
    spriteController:addTexture("public/expeditionIcon.pvr.ccz")

    spriteController:addPlist("public/localWar/localWar.plist")
    spriteController:addTexture("public/localWar/localWar.png")

    spriteController:addPlist("public/dimensionalWar/dimensionalWar.plist")
    spriteController:addTexture("public/dimensionalWar/dimensionalWar.pvr.ccz")
    return nc
end

--设置或修改每个Tab页签
function arenaTotalDialog:resetTab()

    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
         elseif index==1 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+23+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)

         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end

    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 100))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))
        

end

function arenaTotalDialog:initFunctionTb()
    local function callBack1()
        G_openArenaDialog(self.layerNum+1)
    end 

    local function callBack11()
        local td=smallDialog:new()
        local tabStr = {}
        if base.ma==1 then
            local str1 = getlocal("arena_ExercisesDes1")
            local str2 = getlocal("shamBattle_ExercisesDes1")
            local str3 = getlocal("shamBattle_ExercisesDes2")
            local str4 = getlocal("shamBattle_ExercisesDes3")
            local str5 = getlocal("shamBattle_ExercisesDes4")
            local str6 = getlocal("shamBattle_ExercisesDes5")
            tabStr = {" ",getlocal("shamBattle_ExercisesDes6"),str6,str5,str4,str3,str2,str1," "}
          else
            local str1 = getlocal("arena_ExercisesDes1")
            local str2 = getlocal("arena_ExercisesDes2")
            local str3 = getlocal("arena_ExercisesDes3")
            local str4 = getlocal("arena_ExercisesDes4")
            local str5 = getlocal("arena_ExercisesDes5")
            tabStr = {" ",getlocal("shamBattle_ExercisesDes6"),str5,str4,str3,str2,str1," "}
          end
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    -- local function callBack2()
    --     serverWarPersonalVoApi:showMainDialog(self.layerNum+1)
    -- end

    -- local function callBack21()
    --     local td=smallDialog:new()
    --     local str1 = getlocal("serverwar_info1")
    --     local str2 = getlocal("serverwar_info2")
    --     local str3 = getlocal("serverwar_info3")
    --     local str4 = getlocal("serverwar_info4")
    --     local tabStr = {" ",str4,str3,str2,str1," "}
    --     local colorTb = {nil,G_ColorRed,G_ColorWhite,G_ColorWhite,G_ColorWhite,nil}
    --     local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,28,colorTb)
    --     sceneGame:addChild(dialog,self.layerNum+1)
    -- end

    -- local function callBack3()
    --     serverWarTeamVoApi:showMainDialog(self.layerNum+1)
    -- end

    -- local function callBack31()
    --     local td=smallDialog:new()
    --     local str1 = getlocal("serverwarteam_info1")
    --     local str2 = getlocal("serverwarteam_info2")
    --     local str3 = getlocal("serverwarteam_info3")
    --     local str4 = getlocal("serverwarteam_info4")
    --     local str5 = getlocal("serverwarteam_info5")
    --     local tabStr = {" ",str5,str4,str3,str2,str1," "}
    --     local colorTb = {nil,G_ColorRed,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,nil}
    --     local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,28,colorTb)
    --     sceneGame:addChild(dialog,self.layerNum+1)
    -- end

    local function callBack4()
        if base.isAllianceWarSwitch==0 then --军团战开关
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4012"),30)
            do return end
        end
        local selfAlliance=allianceVoApi:getSelfAlliance()
        if(selfAlliance==nil or selfAlliance.aid<=0)then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceWar_errorNeedAlliance"),30)
        else
            require "luascript/script/game/scene/gamedialog/allianceDialog/allianceWar/allianceWarOverviewDialog"
            local td=allianceWarOverviewDialog:new(self.layerNum+1)
            local tbArr={}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_war"),false,self.layerNum+1)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
    end

    local function callBack41()
        PlayEffect(audioCfg.mouseClick)
        -- 显示提示面板 参数1是报名开始时间，参数2是报名截止时间
        local function showInfoPanel(timeStr1,timeStr2)
            local tabStr={}
            local tabColor ={nil,G_ColorYellowPro,nil,G_ColorWhite,nil,G_ColorWhite,nil,G_ColorWhite,nil}
            local td=smallDialog:new()
            local timeContent
            if timeStr1 and timeStr2 then
                timeContent = getlocal("allianceWar_overviewInfo2",{timeStr1,timeStr2})
            else
                timeContent = ""
            end
            tabStr = {"\n",getlocal("allianceWar_overviewInfo3",{allianceWarCfg.prepareTime/60}),"\n",timeContent,"\n",getlocal("allianceWar_overviewInfo1"),"\n",}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23,tabColor)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        -- 如果报名时间数据为空，则请求数据
        if allianceWarVoApi.signUpTime==nil then
            local function signUpCallBack(backFlag)
                if backFlag==true then
                    local timeStr1=allianceWarVoApi:formatTimeStrByTb(allianceWarVoApi.signUpTime.start)
                    local timeStr2=allianceWarVoApi:formatTimeStrByTb(allianceWarVoApi.signUpTime.finish)
                    showInfoPanel(timeStr1,timeStr2)
                else
                    --返回数据有问题，则不显示报名时间的信息
                    showInfoPanel(nil,nil)
                end
            end
            allianceWarVoApi:requestAllianceWarSignUpInfo(signUpCallBack)
        else
            local timeStr1=allianceWarVoApi:formatTimeStrByTb(allianceWarVoApi.signUpTime.start)
            local timeStr2=allianceWarVoApi:formatTimeStrByTb(allianceWarVoApi.signUpTime.finish)
            showInfoPanel(timeStr1,timeStr2)
        end
    end

    local function callBack5()
        PlayEffect(audioCfg.mouseClick)
        if(playerVoApi:getPlayerLevel()<accessoryCfg.accessoryUnlockLv)then
            chapterTaskVoApi:stopCurStep()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{accessoryCfg.accessoryUnlockLv}),30)
        else
          -- self.tipSp:setVisible(false)
          accessoryVoApi:showSupplyDialog(self.layerNum+1,true)
        end
    end
   
    local function callBack51()
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,{" ",getlocal("elite_challenge_desc_6"),getlocal("elite_challenge_desc_5"),getlocal("elite_challenge_desc_4"),getlocal("elite_challenge_desc_3"),getlocal("elite_challenge_desc_2"),getlocal("elite_challenge_desc_1")," "},23)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    local function callBack6()
        require "luascript/script/game/scene/gamedialog/warDialog/tankDefenseDialog"
        local td=tankDefenseDialog:new(3)
        local tbArr={getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("fleetInfoTitle2"),true,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
   
    local function callBack61()
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,{" ",getlocal("info_defence_ship_3"),getlocal("info_defence_ship_2"),getlocal("info_defence_ship_1")," "},23)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    self.functionTb={
    -- 舰队入口
    -- {icon="mainBtnTeam.png",nameKey="mainFleet",callBack=callBack6,callBack2=callBack61,type=6, index = 1}, -- 部队
    }
    -- 配件入口
    if base.ifAccessoryOpen==1 then
      local AccessoryTb={icon="icon_supply_lines.png",nameKey="accessory_title_2",callBack=callBack5,callBack2=callBack51,type=5, index = 1} -- 补给线
      local state,taskCfg,step = chapterTaskVoApi:getGuideState()
        if state and state ~= "false" and taskCfg.type == "jq16" then
            AccessoryTb={icon="icon_supply_lines.png",nameKey="accessory_title_2",callBack=callBack5,callBack2=callBack51,type=5, index = -1}
            table.insert(self.functionTb,AccessoryTb)
        else
            table.insert(self.functionTb,AccessoryTb)
        end
      
    end
    -- 军事演习入口
    if base.ifMilitaryOpen==1 then
      local arenaTb= {icon="arenaIcon.png",nameKey="arena_title",callBack=callBack1,callBack2=callBack11,type=1, index = 3}--军事演习
      local state,taskCfg,step = chapterTaskVoApi:getGuideState()
        if state and state ~= "false" and taskCfg.type == "jq35" then
            arenaTb= {icon="arenaIcon.png",nameKey="arena_title",callBack=callBack1,callBack2=callBack11,type=1, index = -1}--军事演习
            table.insert(self.functionTb,arenaTb)
        else
            table.insert(self.functionTb,arenaTb)
        end
      
    end
    -- 军团战入口
    if base.isAllianceWarSwitch==1 then
      local allianceBattleTb= {icon="mainBtnFireware.png",nameKey="alliance_war",callBack=callBack4,callBack2=callBack41,type=4, index = 4} -- 军团战
      table.insert(self.functionTb,allianceBattleTb)
    end

    --  新军团战入口
    if base.allianceWar2Switch>0 then
        local function callBack10()
            if base.allianceWar2Switch==0 then --新军团战开关
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4012"),30)
                do return end
            end
            local selfAlliance=allianceVoApi:getSelfAlliance()
            if(selfAlliance==nil or selfAlliance.aid<=0)then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceWar_errorNeedAlliance"),30)
            else
                local td=allianceWar2OverviewDialog:new(self.layerNum+1)
                local tbArr={}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_war"),true,self.layerNum+1)
                sceneGame:addChild(dialog,self.layerNum+1)
            end
        end
        local function callBack101()
            local td=smallDialog:new()
            local str1 = getlocal("alliance_active_des1")
            local str2 = getlocal("alliance_active_des2")
            local tabStr = {" ",str2,str1," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local allianceWarTb={icon="mainBtnFireware.png",nameKey="alliance_war",callBack=callBack10,callBack2=callBack101,type=6,index=5}
        table.insert(self.functionTb,allianceWarTb)
    end

    

    local function callBack3()
        if playerVoApi:getPlayerLevel()<25 then
          smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("expeditionNotEnough"),30)
          do return end
        end

        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                require "luascript/script/game/scene/gamedialog/expedition/expeditionDialog"
                local vrd=expeditionDialog:new()
                local vd = vrd:init(self.layerNum+1)
            end
        end
        socketHelper:expeditionGet(callback)

    end

    local function callBack31()
        local td=smallDialog:new()
        local str1 = getlocal("expeditionTotalInfo1")
        local str2 = getlocal("expeditionTotalInfo2")
        local str3 = getlocal("expeditionTotalInfo3")
        local tabStr = {" ",str3,str2,str1," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    -- 远征军
    if base.heroSwitch==1 and base.expeditionSwitch==1 then
        local yuanzhengTb ={icon="expeditionIcon.png",nameKey="expedition",callBack=callBack3,callBack2=callBack31, index = 6}
        table.insert(self.functionTb,yuanzhengTb)
    end
    
    -- 区域战
    if base.localWarSwitch==1 then
        local function callBack71()
            local td=smallDialog:new()
            local str1 = getlocal("local_war_info1")
            local str2 = getlocal("local_war_info2",{localWarCfg.prepareTime})
            local str3 = getlocal("local_war_info3")
            local str4 = getlocal("local_war_info4")
            local str5 = getlocal("local_war_info5",{localWarCfg.limitLevel})
            local tabStr = {" ",str5,str4,str3,str2,str1," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local function callBack7()
            if playerVoApi:getPlayerLevel()<localWarCfg.limitLevel then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("local_war_level_limit",{localWarCfg.limitLevel}),30)
                do return end
            end
            local function getApplyDataCallback()
                require "luascript/script/game/gamemodel/localWar/localWarFightVoApi"
                localWarVoApi:showMainDialog(self.layerNum+1)
            end
            localWarVoApi:getApplyData(getApplyDataCallback)
        end
        local localWarTb={icon="RegionalStationsIcon.png",nameKey="local_war_title",callBack=callBack7,callBack2=callBack71, index = 7}
        table.insert(self.functionTb,localWarTb)
    end
    
    --异元战场入口
    if base.dimensionalWarSwitch==1 then
        local function callBack11()
            if playerVoApi:getPlayerLevel()<userWarCfg.limitLevel then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("local_war_level_limit",{userWarCfg.limitLevel}),30)
                do return end
            end
            local function getApplyDataCallback( ... )
                dimensionalWarVoApi:showMainDialog(self.layerNum+1)
            end
            dimensionalWarVoApi:getApplyData(getApplyDataCallback)
        end
        local function callBack111()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                local td=smallDialog:new()
                local str1 = getlocal("dimensionalWar_enter_desc1")
                local str2 = getlocal("dimensionalWar_enter_desc2",{userWarCfg.limitLevel})
                local str3 = getlocal("dimensionalWar_enter_desc3")
                local str4 = getlocal("dimensionalWar_enter_desc4",{userWarCfg.maxApplyNum})
                local str5 = getlocal("dimensionalWar_enter_desc5")
                local tabStr = {" ",str5,str4,str3,str2,str1," "}
                local colorTb = {nil,G_ColorRed,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,nil}
                local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23,colorTb)
                sceneGame:addChild(dialog,self.layerNum+1)
            end
        end
        local dimensionalWarTb={icon="dimensionalWarIcon.png",nameKey="dimensionalWar_title",callBack=callBack11,callBack2=callBack111,index=8}
        table.insert(self.functionTb,dimensionalWarTb)
    end

    local function callBack12()

        if alienMinesVoApi:checkIsActive()==true or base.amap==2 then
            if alienMinesVoApi:checkOpen()==true then
                local function callback(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        if sData and sData.data then
                            alienMinesVoApi:setInfoVo(sData.data)
                            require "luascript/script/game/scene/gamedialog/alienMines/alienMinesMapDialog"
                            local td=alienMinesMapDialog:new()
                            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alienMines"),true,self.layerNum+1)
                            sceneGame:addChild(dialog,self.layerNum+1)
                        end
                    end
                end
                local startTime = alienMinesVoApi:getBeginAndEndtime(true)
                if startTime then
                   require "luascript/script/game/scene/gamedialog/alienMines/alienMinesMapDialog"
                    local td=alienMinesMapDialog:new()
                    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alienMines"),true,self.layerNum+1)
                    sceneGame:addChild(dialog,self.layerNum+1)
                else
                    socketHelper:alienMinesGet(callback)
                end
            else
                local level
                if(base.alienTechOpenLv and base.alienTechOpenLv>alienMineCfg.needLevel)then
                    level=base.alienTechOpenLv
                else
                    level=alienMineCfg.needLevel
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{level}),30)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage5019"),30)
        end
    end

    local function callBack121()
        local td=smallDialog:new()
        local time1 = string.format("%02d:%02d",alienMineCfg.startTime[1],alienMineCfg.startTime[2])
        local time2 = string.format("%02d:%02d",alienMineCfg.endTime[1],alienMineCfg.endTime[2])
        local str1 = getlocal("alienMines_info1")
        local str2 = getlocal("alienMines_info2",{time1,time2})
        local needlevel
        if(base.alienTechOpenLv and base.alienTechOpenLv>alienMineCfg.needLevel)then
            needlevel=base.alienTechOpenLv
        else
            needlevel=alienMineCfg.needLevel
        end
        local str3 = getlocal("alienMines_info3",{needlevel})
        local str4 = "3." .. getlocal("alienMines_info4")
        local tabStr = {" ",str4,str3,str2,str1," "}
        local colorTb = {nil,G_ColorRed,G_ColorWhite,G_ColorWhite,G_ColorYellowPro,nil}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,28,colorTb)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    -- 异星矿场
    local alienMinesTb={icon="Icon_BG.png",nameKey="alienMines",callBack=callBack12,callBack2=callBack121,type=4,index=9}
    if base.alien==1 and (base.amap==1 or base.amap==2)  then
        table.insert(self.functionTb,alienMinesTb)
    end

    if base.killRaceSwitch==1 and killRaceVoApi:isShowKillRace()==true then
        -- 赛季
        local season = killRaceVoApi:getSeason()
        if season>0 then
            local function callBack131()
                local td=smallDialog:new()
                local str1 = getlocal("killRace_desce_info_1")
                local str2 = getlocal("killRace_desce_info_2")
                local str3 = getlocal("killRace_desce_info_3",{killRaceCfg.levelLimit})
                local tabStr = {" ",str3,str2,str1," "}
                local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23)
                sceneGame:addChild(dialog,self.layerNum+1)
            end
            local function callBack13()
                -- 等级不足
                if playerVoApi:getPlayerLevel()<killRaceVoApi:getPermitLevel() then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("local_war_level_limit",{killRaceVoApi:getPermitLevel()}),30)
                    do return end
                end
                -- 状态，数据维护倒计时
                local status,cdTime = killRaceVoApi:getSeasonStatus()
                -- 数据维护期,不能进入
                if status==3 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_clear_data_stauts_prompt",{GetTimeStrForFleetSlot(cdTime)}),30)
                    do return end
                end
                killRaceVoApi:showKillRaceDialog(self.layerNum+1)
            end
            local killRaceTb={icon="killRaceIcon.png",nameKey="killRace_title",callBack=callBack13,callBack2=callBack131, index = 2}
            table.insert(self.functionTb,killRaceTb)
        end
    end

    if base.championshipWarSwitch == 1 and championshipWarVoApi:getWarState() ~= -1 then
        spriteController:addPlist("public/championshipWar/champImages.plist")
        spriteController:addTexture("public/championshipWar/champImages.png")
        spriteController:addPlist("public/championshipWar/champImages2.plist")
        spriteController:addTexture("public/championshipWar/champImages2.pvr.ccz")
        self.isAddChampPlist = true
        local function callBack14()
            local openFlag, openLv = championshipWarVoApi:isOpen()
            if openFlag ~= 1 then
                local tipStr = ""
                if openFlag == -1 then
                    tipStr = getlocal("elite_challenge_unlock_level", {openLv})
                elseif openFlag == -2 then
                    tipStr = getlocal("championshipWar_no_alliance")
                end
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tipStr, 30)
                do return end
            end
            local state, dt = championshipWarVoApi:getWarState()
            if state == 40 then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("championshipWar_restbattle_tip", {GetTimeForItemStrState(dt)}), 30)
                do return end
            elseif state == -1 then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("dailyAnswer_tab1_question_title1"), 30)
                do return end
            end
            championshipWarVoApi:showMainDialog(self.layerNum + 1)
        end
        local function callBack141()
            local warCfg = championshipWarVoApi:getWarCfg()
            local td = smallDialog:new()
            local tabStr = {" ", getlocal("championshipWar_rule3"), getlocal("championshipWar_rule2"), getlocal("championshipWar_rule1", {math.floor(warCfg.warCycle / 86400),championshipWarVoApi:getOpenLevel()}), " "}
            local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 28,nil,nil,nil,true)
            sceneGame:addChild(dialog, self.layerNum + 1)
        end
        local championshipTb = {icon="Icon_BG.png", icon2 = "champ_point.png", nameKey = "championshipWar_title", callBack = callBack14, callBack2 = callBack141}
        table.insert(self.functionTb, championshipTb)
    end

    if base.unionDrillSwitch==1 and playerVoApi:getPlayerLevel()>=unionDrillCfg.main.showLevel then
        local function showInfoHandler()
            local td=smallDialog:new()
            local str1 = getlocal("unionDrill_funcInfo1",{unionDrillCfg.main.unlocklevel})
            local str2 = getlocal("unionDrill_funcInfo2")
            local str3 = getlocal("unionDrill_funcInfo3")
            local tabStr = {" ",str3,str2,str1," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local function enterFuncHandler()
            unionDrillVoApi:showMainDialog(self.layerNum+1)
        end
        local funcVo={icon2="unionDrill_icon.png", icon="blueBg.png", nameKey="unionDrill_title", callBack=enterFuncHandler, callBack2=showInfoHandler, index=0}
        table.insert(self.functionTb,funcVo)
    end

    if serverSeaWarTeamVoApi:isOpen() then
        local function showInfoHandler()
            local td=smallDialog:new()
            local str1 = getlocal("serverSeaWarTeam_info1")
            local str2 = getlocal("serverSeaWarTeam_info2")
            local str3 = getlocal("serverSeaWarTeam_info3")
            local tabStr = {" ",str3,str2,str1," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local function enterFuncHandler()
            serverSeaWarTeamVoApi:showMainDialog(self.layerNum+1)
        end
        local funcVo={icon2="serverSeaWarTeam_mainIcon2.png", icon="blueBg.png", nameKey=getlocal("serverSeaWarTeam_title"), callBack=enterFuncHandler, callBack2=showInfoHandler, index=serverSeaWarTeamVoApi:isStart() and 0 or 999}
        table.insert(self.functionTb,funcVo)
    end

    if blueCaveVoApi:checkOpen() then
        local function showInfoHandler()
            local td=smallDialog:new()
            local str1 = getlocal("blueCave_mainInfo1")
            local str2 = getlocal("blueCave_mainInfo2")
            local str3 = getlocal("blueCave_mainInfo3")
            local str4 = getlocal("blueCave_mainInfo4")
            local str5 = getlocal("blueCave_mainInfo5")
            local tabStr = {" ",str5,str4,str3,str2,str1," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local function enterFuncHandler()
            blueCaveVoApi:showMainDialog(self.layerNum+1)
        end
        local funcVo={icon2="blueCave_buildTipIcon.png", icon="blueBg.png", nameKey=getlocal("blueCave_title"), callBack=enterFuncHandler, callBack2=showInfoHandler, index=10}
        table.insert(self.functionTb,funcVo)
    end

    if narrowBattleVoApi:checkOpen() == true then
        local function showInfoHandler()
            local td=smallDialog:new()
            local str1 = getlocal("narrowBattle_mainInfo1")
            local str2 = getlocal("narrowBattle_mainInfo2")
            local str3 = getlocal("narrowBattle_mainInfo3")
            local tabStr = {" ",str3,str2,str1," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local function enterFuncHandler()
            narrowBattleVoApi:showMainDialog(self.layerNum+1)
        end
        local funcVo={icon="narrowBattle_icon.png", nameKey=getlocal("narrowBattle_title"), callBack=enterFuncHandler, callBack2=showInfoHandler, index=0, isNarrow=true}
        table.insert(self.functionTb,funcVo)
    end

    local function sortAsc(a, b)
        if a and b and a.index and b.index and tonumber(a.index) and tonumber(b.index) then
            return a.index < b.index
        end
    end
    table.sort(self.functionTb,sortAsc)
end

--设置对话框里的tableView
function arenaTotalDialog:initTableView()
    self:initFunctionTb()
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-25-120),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,30))
    self.bgLayer:addChild(self.tv)

    self.tv:setMaxDisToBottomOrTop(120)
    
    if self.notCheckGuid ~= true and base.ifAccessoryOpen==1 and (accessoryVoApi:getGuideStep()==0)then
        local lv=playerVoApi:getPlayerLevel()
        if(lv>=8 and lv<=10)then
            accessoryGuideMgr:setCurStep(1)
            accessoryVoApi:setGuideStep(1)
        end
    end

    local ctb={
        {taskType="jq16", parent=self.bgLayer, posTb=ccp(550, G_SH-500)},
    }
    G_checkTaskGuide(ctb)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function arenaTotalDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
       return SizeOfTable(self.functionTb)
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize
       tmpSize=CCSizeMake(400,160)
         
       return  tmpSize
       
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()
       local rect = CCRect(0, 0, 50, 50);
       local capInSet = CCRect(20, 20, 10, 10);
       local function cellClick(hd,fn,idx)
           --return self:cellClick(idx)
       end
       
       local hei =150
       local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",capInSet,cellClick)
       backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40, hei))
       backSprie:ignoreAnchorPointForPosition(false);
       backSprie:setAnchorPoint(ccp(0,0));
       backSprie:setTag(1000+idx)
       backSprie:setIsSallow(false)
       backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
       cell:addChild(backSprie,1)

       local mIcon=CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].icon)
       mIcon:setScale(100/mIcon:getContentSize().width)
       mIcon:setAnchorPoint(ccp(0,0.5))
       mIcon:setPosition(ccp(10,backSprie:getContentSize().height/2))
       backSprie:addChild(mIcon)
       if self.functionTb[idx+1].icon2 then
           local mIcon2=CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].icon2)
           mIcon2:setScale((mIcon:getContentSize().width - 10)/mIcon2:getContentSize().width)
           mIcon2:setAnchorPoint(ccp(0.5,0.5))
           mIcon2:setPosition(getCenterPoint(mIcon))
           mIcon:addChild(mIcon2)
       end

       local qualityLb=GetTTFLabelWrap(getlocal(self.functionTb[idx+1].nameKey),G_t4,CCSizeMake(210,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
       qualityLb:setAnchorPoint(ccp(0,0.5))
       qualityLb:setPosition(ccp(mIcon:getPositionX()+115,backSprie:getContentSize().height/2))---30))
       backSprie:addChild(qualityLb)

       local function callBack()
            -- 0604添加tv拖动判断
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                self.functionTb[idx+1].callBack2()
            end
       end

       local menuItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",callBack,11,nil,nil)
       local menu = CCMenu:createWithItem(menuItem);
       menu:setPosition(ccp(360,backSprie:getContentSize().height/2));
       menu:setTouchPriority(-(self.layerNum-1)*20-2);
       backSprie:addChild(menu,3);


       local function onSelectAll()
            -- 0604添加tv拖动判断
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                self.functionTb[idx+1].callBack()
            end
       end
       local selectAllItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onSelectAll,nil,getlocal("allianceWar_enter"),G_t8)
       selectAllItem:setAnchorPoint(ccp(1,0.5))
       local selectAllBtn=CCMenu:createWithItem(selectAllItem);
       selectAllBtn:setTouchPriority(-(self.layerNum-1)*20-2);
       selectAllBtn:setPosition(ccp(backSprie:getContentSize().width-10,backSprie:getContentSize().height/2))
       backSprie:addChild(selectAllBtn)

       if self.functionTb[idx+1].isNarrow == true then
            self.narrowBtnItem = selectAllItem
       end
       
       if self.functionTb[idx+1].type==3 then
          self.tipSp = CCSprite:createWithSpriteFrameName("IconTip.png")
          self.tipSp:setPosition(ccp(selectAllItem:getContentSize().width-10,selectAllItem:getContentSize().height-10))
          self.tipSp:setTag(11)
          self.tipSp:setVisible(false)
          selectAllItem:addChild(self.tipSp)
          if serverWarTeamVoApi:isTotalShowTip()==true then
              self.tipSp:setVisible(true)
          end
       end      
       
       return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

--点击tab页签 idx:索引
function arenaTotalDialog:tabClick(idx)
        PlayEffect(audioCfg.mouseClick)
        
        for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:tabClickColor(idx)
            self:doUserHandler()
            self:getDataByType(idx)
            
         else
            v:setEnabled(true)
         end
    end

    self:resetForbidLayer()
end

--用户处理特殊需求,没有可以不写此方法
function arenaTotalDialog:doUserHandler()

end

--点击了cell或cell上某个按钮
function arenaTotalDialog:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        if self.expandIdx["k"..(idx-1000)]==nil then
                self.expandIdx["k"..(idx-1000)]=idx-1000
                self.tv:openByCellIndex(idx-1000,120)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,800)
        end
    end
end

function arenaTotalDialog:tick()
    if self.tipSp then
        if serverWarTeamVoApi:isTotalShowTip()==true then
            self.tipSp:setVisible(true)
        else
            self.tipSp:setVisible(false)
        end
    end
    if G_isNull(self.narrowBtnItem) == false then
        if narrowBattleVoApi:checkCanReward() == true then
            G_addRedPointSp(self.narrowBtnItem,ccp(150,45))
        else
            G_removeRedPointSp(self.narrowBtnItem)
        end
    end
end

function arenaTotalDialog:dispose()
    if self.isAddChampPlist == true then
        spriteController:removePlist("public/championshipWar/champImages.plist")
        spriteController:removeTexture("public/championshipWar/champImages.png")
        spriteController:removePlist("public/championshipWar/champImages2.plist")
        spriteController:removeTexture("public/championshipWar/champImages2.pvr.ccz")
    end
    self.isAddChampPlist = nil
    self.tipSp=nil
    self.expandIdx=nil
    self.notCheckGuid = nil
    
    self=nil

    spriteController:removePlist("public/expeditionIcon.plist")
    spriteController:removeTexture("public/expeditionIcon.pvr.ccz")

    spriteController:removePlist("public/localWar/localWar.plist")
    spriteController:removeTexture("public/localWar/localWar.png")
    
    spriteController:removePlist("public/dimensionalWar/dimensionalWar.plist")
    spriteController:removeTexture("public/dimensionalWar/dimensionalWar.pvr.ccz")
end




