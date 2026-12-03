GT_tankfactory=11
GT_tankfactory2=12
GT_tankTuning=13
GT_build="build"
GT_tech=3
GT_buildCenter=9

function G_goto(type, layerNum, btnIdx, ptb)
    print("goto.....", type, btnIdx)
    local ptb=ptb or {}
    btnIdx=btnIdx or 0
    if ptb.noCloseAll==nil then
        G_closeAllCommonDialog()
    end
    local returnObj=nil
    if tonumber(type)==GT_tankfactory or tonumber(type)==GT_tankfactory2 then
        G_gotoTankFactory(tonumber(type), layerNum, btnIdx, ptb)
    elseif tonumber(type)==GT_tankTuning then
        G_gotoTankTuning(tonumber(type), layerNum, btnIdx, ptb)
    elseif type==GT_build then
        returnObj=G_gotoBuild(tonumber(ptb.bid), layerNum, ptb)
    elseif type==GT_tech then
        returnObj=G_gotoTech(tonumber(type), layerNum, btnIdx, ptb)
    end
    return returnObj
end

-- 跳转造船厂(调用G_goto，不要直接调此方法)
function G_gotoTankFactory(bid, layerNum, btnIdx, ptb)
    local isShowPoint,taskFinishNeedLv=nil,nil
    if ptb then
        isShowPoint,taskFinishNeedLv=ptb.isShowPoint,ptb.taskFinishNeedLv
    end
    local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
    require "luascript/script/game/scene/gamedialog/portbuilding/tankFactoryDialog"
    local td=tankFactoryDialog:new(bid,layerNum+1, isShowPoint, taskFinishNeedLv, btnIdx or 0)
    local bName=getlocal(buildingCfg[6].buildName)
    local tbArr={getlocal("buildingTab"),getlocal("startProduce"),getlocal("chuanwu_scene_process")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,bName,true,layerNum+1)
    sceneGame:addChild(dialog,layerNum+1)
end

-- 跳转改船厂(调用G_goto，不要直接调此方法)
function G_gotoTankTuning(bid, layerNum, btnIdx, ptb)
    require "luascript/script/game/scene/gamedialog/portbuilding/tankTuningDialog"
    local isShowPoint,taskFinishNeedLv=nil,nil
    if ptb then
        isShowPoint = ptb.isShowPoint
        taskFinishNeedLv = ptb.taskFinishNeedLv
    end
    local td=tankTuningDialog:new(bid,layerNum+1, isShowPoint, taskFinishNeedLv, btnIdx or 0)
    local bType=buildingVoApi:getBuildTypeById(bid)
    local bName=getlocal(buildingCfg[bType].buildName)
    local tbArr={getlocal("buildingTab"),getlocal("upgradeShip"),getlocal("chuanwu_scene_process")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,bName,true,3)
    sceneGame:addChild(dialog,layerNum+1)
end

-- 跳转科技界面
function G_gotoTech(bid, layerNum, btnIdx, ptb)
    require "luascript/script/game/scene/gamedialog/portbuilding/techCenterDialog"
    local td=techCenterDialog:new(bid,layerNum,ptb.isShowPoint,ptb.taskFinishNeedLv)
    local bType=buildingVoApi:getBuildTypeById(bid)
    local bName=getlocal(buildingCfg[bType].buildName)
    local tbArr={getlocal("building"),getlocal("startResearch")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,bName,true,layerNum)
    td:tabClick(btnIdx or 0)
    sceneGame:addChild(dialog,layerNum)
end

-- 跳转建造界面
function G_gotoBuild(bid, layerNum, ptb)
    if G_checkBuildLv(bid)==nil then
        require "luascript/script/game/scene/gamedialog/homeBuildUpgradeDialog"
        local td=homeBuildUpgradeDialog:new(bid,layerNum+1,ptb.isShowPoint,ptb.taskFinishNeedLv)
        local tbArr={}
        local bType=buildingVoApi:getBuildTypeById(bid)
        local bName=getlocal(buildingCfg[bType].buildName)
        if bType == 21 then
            bName = getlocal("relic_build_title")
        end
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,bName,true,layerNum)
        sceneGame:addChild(dialog,layerNum+1)
        return td
    else
        return nil
    end
end

function G_checkBuildLv(bid)
    if bid<16 or bid>100 then --port场景建筑
        local bvo=buildingVoApi:getBuildiingVoByBId(bid)
        if bvo:getStatus()==-1 then 
            local tipStr = ""
            if bid == 108 then -- 战争塑像
                tipStr = getlocal("joinNeedLv",{warStatueVoApi:getBuildingUnlockLevel()})
            elseif bid==112 then -- 精锐基地（精英战舰）
                tipStr = getlocal("joinNeedLv",{eliteShipVoApi:getOpenLevel()})
            elseif bid==113 then -- 塔防
                if base.towerDefence==1 then
                    tipStr = getlocal("td_lb20")
                else
                    tipStr = getlocal("backstage180")
                end
            elseif bid==106 then -- 航空基地
                tipStr = getlocal("joinNeedLv",{planeVoApi:getOpenLevel()})
            elseif bid==2 then -- 仓库
                tipStr = getlocal("unlockNeedBaseLv",{3})
            elseif bid==3 then -- 科研中心
                tipStr = getlocal("unlockNeedBaseLv",{5})
            elseif bid==4 then -- 仓库
                tipStr = getlocal("unlockNeedBaseLv",{6})
            elseif bid==5 then -- 仓库
                tipStr = getlocal("unlockNeedBaseLv",{11})
            elseif bid==6 then -- 装置车间
                tipStr = getlocal("unlockNeedBaseLv",{7})
            elseif bid==7 then -- 军团
                tipStr = getlocal("unlockNeedBaseLv",{5})
            elseif bid==12 then -- 造船厂
                tipStr = getlocal("unlockNeedBaseLv",{13})
            elseif bid==13 then -- 改船厂
                tipStr = getlocal("unlockNeedBaseLv",{13})
            else
                tipStr = getlocal("port_scene_building_tip_"..tostring(bid-1))
            end
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
            return true
        end
    end
end

-- closeFlag 是否关闭现在所有的板子
function G_goToDialog(type,layerNum,closeFlag,params)
    print(type)
    local acTitle,tabTb
    if type=="cn" or type=="cn2" or type=="xt" then -- 关卡
        if closeFlag then
            G_closeAllCommonDialog()
        end

        --关卡界面，板子
        -- 参数为1时会先申请关卡科技数据, 参数为nil则不申请
        storyScene:setShow(1)
        local sid=checkPointVoApi:getUnlockNum()
        local storyMapDialog,checkPointTab=storyScene:getStoryMap(sid)
        local dialog=storyMapDialog:init(layerNum+1,checkPointTab)
        sceneGame:addChild(dialog,layerNum+1)
    elseif type=="jq" then--剧情关卡
        G_closeAllCommonDialog()
        storyScene:setShow(1,1)
    elseif type=="fm" then
        G_closeAllCommonDialog()
        acLoggingVoApi:showDialog(3)
    elseif type=="centerBuild" then --主基地
        G_goto(GT_build, layerNum+1, nil, {bid=1})
    elseif type == "au1" then
        G_closeAllCommonDialog()
        armyUniformVoApi:showBagDialog(layerNum+1, 0)
    elseif  type == "au2" or type == "au3" then
        G_closeAllCommonDialog()
        armyUniformVoApi:showBagDialog(layerNum+1, 1)
    elseif type=="tl" or type=="playerSkill" or type=="playerInfo" then--玩家面板--购买体力
        G_closeAllCommonDialog()
        local td = playerVoApi:showPlayerDialog(1,layerNum)
        if type=="tl" or type=="playerInfo" then
            td:tabClick(0)
            if type=="tl" then
                --购买体力
                G_buyEnergy(layerNum+1)
            end
        elseif type== "playerSkill" then
            td:tabClick(1)
        end 

    elseif type=="pdn" then
        G_closeAllCommonDialog()
        if poseidonVoApi then
            poseidonVoApi:showMainDialog(3)
        end
    elseif type=="honors" then
        G_closeAllCommonDialog()
        local td = playerVoApi:showPlayerDialog(1,layerNum,true)

        local lv,cur,nextV = playerVoApi:getHonorInfo()
        if lv>=playerVoApi:getMaxLvByKey("roleMaxLevel") or G_isToday(base.userInfoDaily_honors) then
            do return end
        end
        require "luascript/script/game/scene/gamedialog/prestigeDialog"
        local td=prestigeDialog:new(layerNum+1)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("reputation_scene_title"),true,layerNum+1)
        sceneGame:addChild(dialog,layerNum+1)
    elseif type == "vipShop"  then -- vip特权商店
        if closeFlag then
            G_closeAllCommonDialog()
        end

        if base.vipshop2 ~= 1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("building_not_open"),30)
            do return end
        end

        if supplyShopVoApi:checkSwitchOpen() == true then
            supplyShopVoApi:showMainDialog(layerNum+1, 2)
        else
            spriteController:addPlist("public/vipShop2Images.plist")
            spriteController:addTexture("public/vipShop2Images.pvr.ccz")
            spriteController:addPlist("public/aczglb.plist")
            spriteController:addTexture("public/aczglb.png")
        
            acVipShop2VoApi:showDialog(layerNum+1)
        end
    elseif type=="cj" then --国庆抽奖
        G_closeAllCommonDialog()
        acTitle = getlocal("activity_nationalDay_title")
        tabTb={getlocal("activity_nationalDay_tab1"),getlocal("activity_nationalDay_tab2"),getlocal("activity_nationalDay_tab3")}
        local vd = acNationalDayDialog:new():init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,acTitle,true,layerNum);
        sceneGame:addChild(vd,layerNum+1)
    elseif type=="acallianceshare" then --军团分享
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acAllianceshare.plist")
        if G_isPressedPkg()==false then
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
        else
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/accessoryImage.plist")
        end
        G_closeAllCommonDialog()
        acTitle = getlocal("activity_allianceshare_title")
        tabTb={getlocal("ac_allianceshare_tab1"),getlocal("ac_allianceshare_tab2")}
        local vd = acAllianceshareDialog:new():init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,acTitle,true,layerNum);
        -- vd:tabClick(0)
        sceneGame:addChild(vd,layerNum+1)
    elseif type=="sgshop" then--闪购市场
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acDouble11.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acSgshop.plist")
        G_closeAllCommonDialog()
        local vo=acSgshopVoApi:getAcVo()
        local vStr=1
        if vo.version and vo.version~=1 then
            vStr=2
        end
        acTitle = getlocal("activity_sgshop_title_v"..vStr)
        tabTb ={getlocal("activity_sgshop_tab1_v"..vStr),getlocal("activity_sgshop_tab2_v"..vStr),getlocal("activity_sgshop_tab3_v"..vStr)}
        local vd = acSgshopDialog:new(layerNum,2):init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,acTitle,true,layerNum);
        -- vd:tabClick(0)
        sceneGame:addChild(vd,layerNum+1)
    elseif type=="double112019" or type == "ssyxf" then--2019双十一
        if closeFlag then
            G_closeAllCommonDialog()
        end
        -- G_ap("public/acDouble112019")
        -- G_ap("public/acTopBkg",1)
        -- G_ap("public/acDouble11",1)
        -- G_ap("public/acDouble112019Ac")
        -- G_ap("public/ac_germancard",1)

        require "luascript/script/game/scene/gamedialog/activityAndNote/activityAndNoteDialog"
        local acAndNote = activityAndNoteDialog:new()
        local tbArr={getlocal("activity"),getlocal("dailyActivity_title"),getlocal("note")}
        local vd = acAndNote:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("activityAndNote_title"),true,layerNum);
        sceneGame:addChild(vd,layerNum);

        local vo=acDouble112019VoApi:getAcVo()
        local tabClickIndex = 2
		if vo and (vo.acCfg.appear and vo.acCfg.appear == 3) then
            tabClickIndex = 1
		end
        acTitle, tabTb = acDouble112019VoApi:getAcTitle()
        
        local vd = acDouble112019Dialog:new(layerNum+1,tabClickIndex):init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,acTitle,true,layerNum+1);
        sceneGame:addChild(vd,layerNum+1)
    elseif type=="double112018" then--闪购市场
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acDouble11.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acSgshop.plist")
        G_closeAllCommonDialog()
        acTitle = getlocal("ac_double112018_title")
        tabTb ={getlocal("ac_double112018_tab1"),getlocal("ac_double112018_tab2"),getlocal("ac_double112018_tab3")}
        local vd = acDouble112018Dialog:new(layerNum,2):init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,acTitle,true,layerNum);
        sceneGame:addChild(vd,layerNum+1)
    elseif type=="pp" or type=="ps" or type=="pp2" or type=="fc" or type=="cj2" or type=="fs" or type=="km" or type=="cj3" or type=="jy" or type=="jg" or type=="jj3" or type=="zw" then -- 世界地图
        if closeFlag then
            G_closeAllCommonDialog()
        end
        mainUI:changeToWorld()
    elseif type=="pe" or type=="pe2" or type=="jc" or type=="jh" or type=="sh" or type=="db" or type=="az" or type=="up1" or type=="up2" then -- 世界地图
        if closeFlag then
            G_closeAllCommonDialog()
        end
        mainUI:changeToWorld()
    elseif type=="fa" then -- 世界地图--叛军
        if base.isRebelOpen~=1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ifRebelOpen_false"),30)
            do return end
        end
        if closeFlag then
            G_closeAllCommonDialog()
        end
        mainUI:changeToWorld()
    elseif type=="fb" then -- 超级装备
        G_goToDialog2New("superEquip",layerNum,closeFlag)
    elseif type=="zb" then -- 超级装备
        G_goToDialog2New("superEquip",layerNum,closeFlag,1000)
    elseif type=="zd" then
        G_goToDialog2New("superEquip",layerNum,closeFlag,1001)
    elseif type=="au" or type=="at" or type=="pj" or type=="pj1" or type=="pj2" then -- 配件
        if base.ifAccessoryOpen==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage6004"),30)
            do return end
        end
        if (playerVoApi:getPlayerLevel()<accessoryCfg.accessoryUnlockLv) then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{accessoryCfg.accessoryUnlockLv}),30)
            do return end
        end
        if closeFlag then
            G_closeAllCommonDialog()
        end
        accessoryVoApi:showAccessoryDialog(sceneGame,layerNum)
    elseif type=="ab" or type=="cz" then -- 补给线
        if base.ifAccessoryOpen==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage6004"),30)
            do return end
        end
        if (playerVoApi:getPlayerLevel()<accessoryCfg.accessoryUnlockLv) then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{accessoryCfg.accessoryUnlockLv}),30)
            do return end
        end
        if closeFlag then
            G_closeAllCommonDialog()
        end
        accessoryVoApi:showSupplyDialog(layerNum)
    elseif type=="aj" then -- 精炼
        if base.ifAccessoryOpen==0 or accessoryVoApi:switchIsOpen()==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("succinct_false"),30)
            do return end
        end

        if playerVoApi:getPlayerLevel()<50 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{50}),30)
            do return end
        end

        if closeFlag then
            G_closeAllCommonDialog()
        end

        accessoryVoApi:showAccessoryDialog(sceneGame,layerNum)
    elseif type=="js" or type=="jk" or type=="jz" then
        
        local function openHeroTotalDialog( ... )
            G_closeAllCommonDialog()
            require "luascript/script/game/scene/gamedialog/heroDialog/heroTotalDialog"
            local td=heroTotalDialog:new()
            local tbArr={}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("sample_build_name_12"),true,layerNum)
            sceneGame:addChild(dialog,layerNum)
        end
        local heroEquipOpenLv=base.heroEquipOpenLv or 30
        if base.he==1 and playerVoApi:getPlayerLevel()>=heroEquipOpenLv then
            if heroEquipVoApi and heroEquipVoApi.ifNeedSendRequest==true then
                local function callbackHandler4(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData and sData.data.equip then
                            heroEquipVoApi:formatData(sData.data.equip)
                        end
                        if sData and sData.data and sData.data.hchallenge then
                            heroEquipChallengeVoApi:formatData(sData.data.hchallenge)
                        end
                        openHeroTotalDialog()
                    end
                end
                if heroEquipChallengeVoApi:getIfNeedSendECRequest()==true then
                    socketHelper:getHeroEquip(callbackHandler4,1)
                else
                    socketHelper:getHeroEquip(callbackHandler4)
                end
            else
                openHeroTotalDialog()
            end
        else
            openHeroTotalDialog()
        end
    elseif type=="hy" or type=="ht" or type=="cc" then -- 装备研究所
        if base.heroSwitch==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroSwitch_false"),30)
            do return end
        end

        if base.he==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("he_false"),30)
            do return end
        end
        local equipOpenLv=base.heroEquipOpenLv or 30
        if (playerVoApi:getPlayerLevel()<equipOpenLv) then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{equipOpenLv}),30)
            do return end
        end

        if closeFlag then
            G_closeAllCommonDialog()
        end

        if type=="hy" then
            local function openHeroEquipDialog()
                require "luascript/script/game/scene/gamedialog/heroDialog/heroTotalDialog"
                local td=heroTotalDialog:new()
                local tbArr={}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("sample_build_name_12"),true,3)
                sceneGame:addChild(dialog,3)

                local function openEquipLab( ... )
                    heroEquipVoApi:openEquipLabDialog(layerNum)
                end
                
                local function callbackHandler4(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData and sData.data.equip then
                            heroEquipVoApi:formatData(sData.data.equip)
                        end
                        openEquipLab()
                    end
                end
                if heroEquipVoApi and heroEquipVoApi.ifNeedSendRequest==true then
                    socketHelper:getHeroEquip(callbackHandler4)
                else
                    openEquipLab()
                end
            end

            local delay=CCDelayTime:create(0.4)
            local callFunc=CCCallFunc:create(openHeroEquipDialog)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(callFunc)
            local seq=CCSequence:create(acArr)
            sceneGame:runAction(seq)
        elseif type == "cc" then -- 装备研究所材料补给抽奖
            superEquipVoApi:showGetEquipDialog(layerNum,nil,1)
        else
            storyScene:setShow(nil,2)
            -- local function openDialog( ... )
            --     --关卡界面，板子
            --     -- 参数为1时会先申请关卡科技数据, 参数为nil则不申请
            --     storyScene:setShow(nil,2)
            --     local sid=heroEquipChallengeVoApi:getUnlockChapter()
            --     storyScene:getHeroEquipExplore(sid)
            -- end
            -- if heroEquipChallengeVoApi:getIfNeedSendECRequest()==true then
            --     local function callbackHandler5(fn,data)
            --         local ret,sData=base:checkServerData(data)
            --         if ret==true then
            --             if sData and sData.data and sData.data.hchallenge then
            --                 heroEquipChallengeVoApi:formatData(sData.data.hchallenge)
            --             end
            --             openDialog()
            --         end
            --     end
            --     local minpid,maxpid=heroEquipChallengeVoApi:getMinAndMaxPid(1)
            --     local maxPointNum=heroEquipChallengeVoApi:getMaxPointNum()
            --     socketHelper:getEquipExploreList(minpid,maxPointNum,callbackHandler5)
            -- else
            --     openDialog()
            -- end
        end
    elseif type == "ct" or type == "cb" then -- 刺激探宝
        if closeFlag then
            G_closeAllCommonDialog()
        end
        tacticalVoApi:showLotteryDialog(layerNum)

    elseif type=="hu" or type == "jd" then -- 将领装备
        if base.heroSwitch==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroSwitch_false"),30)
            do return end
        end

        if base.he==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("he_false"),30)
            do return end
        end
        local equipLv=base.heroEquipOpenLv or 30
        if (playerVoApi:getPlayerLevel()<equipLv) then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{equipLv}),30)
            do return end
        end

        if closeFlag then
            G_closeAllCommonDialog()
        end

        require "luascript/script/game/scene/gamedialog/heroDialog/heroTotalDialog"
        local td=heroTotalDialog:new()
        local tbArr={}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("sample_build_name_12"),true,3)
        sceneGame:addChild(dialog,3)

        heroVoApi:showTotalDialog(layerNum)
    elseif type=="heroTrial" or type=="jx" then -- 将领试炼
        if base.heroSwitch~=1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroSwitch_false"),30)
            do return end
        end

        if base.heroTrial~=1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ifHeroTrialOpen_false"),30)
            do return end
        end
        require "luascript/script/config/gameconfig/heroAnnealCfg"
        local equipLv=heroTrialVoApi:getLevelLimit()
        if (playerVoApi:getPlayerLevel()<equipLv) then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{equipLv}),30)
            do return end
        end

        if closeFlag then
            G_closeAllCommonDialog()
        end

        local function showDialog()
            require "luascript/script/game/scene/gamedialog/heroDialog/heroTrialDialog"
            local td=heroTrialDialog:new()
            local tbArr={}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("heroTrial_title"),true,layerNum+1)
            sceneGame:addChild(dialog,layerNum+1)
        end

        local taskList = heroTrialVoApi:getTaskList()
        local selectedTask = heroTrialVoApi:getSelectedTask()
        if selectedTask ==nil and (taskList == nil  or  SizeOfTable(taskList) == 0) then
            local function onRequestEnd(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    showDialog()
                end
            end
            socketHelper:heroTrialDataGet(0,0,onRequestEnd)
        elseif selectedTask ~= nil then
            local function onRequestEnd(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData.data.annealog then
                        heroTrialVoApi:updateHelpList(sData.data.annealog)
                    end
                    showDialog()
                end
            end
            socketHelper:heroTrialDataGet(3,nil,onRequestEnd)
        else
            showDialog()
        end

    elseif type=="mb" or type=="mw" or type=="mc" then -- 军事演习

        if base.ifMilitaryOpen==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("arena_noOpen"),30)
            do
                return
            end
        end
        local limitLv=10
        if playerVoApi:getPlayerLevel()<limitLv then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("arena_limit",{limitLv}),30)
            do
                return
            end
        end

        if closeFlag then
            G_closeAllCommonDialog()
        end

        local function openArenaDialog()
            require "luascript/script/game/scene/gamedialog/arenaDialog/arenaTotalDialog"
            local td=arenaTotalDialog:new(layerNum,true)
            local tbArr={}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("arena_total"),true,3)
            sceneGame:addChild(dialog,layerNum)

            G_openArenaDialog(layerNum+1)
        end
        local delay=CCDelayTime:create(0.4)
        local callFunc=CCCallFunc:create(openArenaDialog)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        sceneGame:runAction(seq)

    elseif type=="trade" or type=="rob" or type=="explore" then -- 异星武器
        if base.alienWeaponSwitch==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ifAlienWeaponOpen_false"),30)
            do
                return
            end
        end
        local openLv=alienWeaponCfg.funcOpenLv or 30
        if playerVoApi:getPlayerLevel()<openLv then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienWeapon_building_not_permit",{openLv}),30)
            do
                return
            end
        end
        if closeFlag then
            G_closeAllCommonDialog()
        end
        local function openSWDialog()
            if type=="trade" then
                if alienWeaponTradeVoApi and alienWeaponTradeVoApi.showAlienWeaponTradeDialog then
                    alienWeaponTradeVoApi:showAlienWeaponTradeDialog(sceneGame,layerNum)
                end
            elseif type=="rob" then
                if alienWeaponTradeVoApi and alienWeaponTradeVoApi.showAlienWeaponTradeDialog then
                    alienWeaponTradeVoApi:showAlienWeaponTradeDialog(sceneGame,layerNum,1)
                end
            elseif type=="explore" then
                if alienWeaponExploreVoApi and alienWeaponExploreVoApi.showAlienWeaponExploreDialog then
                    alienWeaponExploreVoApi:showAlienWeaponExploreDialog(true)
                end
            end
        end
        local delay=CCDelayTime:create(0.4)
        local callFunc=CCCallFunc:create(openSWDialog)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        sceneGame:runAction(seq)
    elseif type=="rg" or type=="rs" or type=="ra" or type=="rc" or type=="rt" or type=="alienCenter" or type=="yn" then
        if base.alien==0 or base.richMineOpen==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage16000"),30)
            do
                return
            end
        end

        local playerLv=playerVoApi:getPlayerLevel()
        if playerLv<alienTechCfg.openlevel then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_unlock_player_level",{alienTechCfg.openlevel}),30)
            do
                return
            end
        end

        if (type=="ra" or type=="rs") then
            if base.alienShopSwitch~=1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ifAlienShopOpen_false"),30)
                do return end
            end
            if alienShopCfg and playerVoApi:getPlayerLevel()<alienShopCfg.shopOpenLevel then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_unlock_player_level",{alienTechCfg.openlevel}),30)
                do return end
            end
        end

        G_closeAllCommonDialog()
        
        require "luascript/script/game/scene/gamedialog/alienTechDialog/alienCenterDialog"
        local td = alienCenterDialog:new()
        local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("sample_build_name_11"),true,layerNum+1)
        sceneGame:addChild(vd,layerNum)

        if type=="ra" or type=="rs" then--异星商店
            td:gotoCellByIndex(4)
        elseif type=="rg" then-- 异星资源
            local function callFunc2()
                require "luascript/script/game/scene/gamedialog/alienTechDialog/alienTechDialog"
                local td2 = alienTechDialog:new(3,true,td)
                local tbArr={} 
                local vd2 = td2:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alien_tech_sub_title3"),true,layerNum+2)
                sceneGame:addChild(vd2,layerNum+1)
            end
            callFunc2()
        elseif type=="rc" or type=="rt" then-- 进行X次异星科技开发
            local function callFunc2()
                require "luascript/script/game/scene/gamedialog/alienTechDialog/alienTechDialog"
                local td = alienTechDialog:new(1,nil,td)
                local tbArr={}
                local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alien_tech_title"),true,layerNum+2)
                sceneGame:addChild(vd,layerNum+1)
            end
            callFunc2()
        elseif type=="yn" then
            alienArmsVoApi:showTowerHelloDialog(layerNum+1)
        end
    elseif type=="rb" then -- 攻打X次富矿
        if base.landFormOpen==0 or base.richMineOpen==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("richMineOpen_false"),30)
            do
                return
            end
        end

        if closeFlag then
            G_closeAllCommonDialog()
        end
        mainUI:changeToWorld()

    elseif type=="eb" or type=="er" or type=="ez" then -- 远征
        if base.heroSwitch==0 or base.expeditionSwitch==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage13000"),30)
            do
                return
            end
        end

        local expeditionOpenLv=base.expeditionOpenLv or 25
        if playerVoApi:getPlayerLevel()<expeditionOpenLv then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("expeditionNotEnough",{expeditionOpenLv}),30)
            do return end
        end

         if closeFlag then
            G_closeAllCommonDialog()
        end

        require "luascript/script/game/scene/gamedialog/arenaDialog/arenaTotalDialog"
        local td=arenaTotalDialog:new(3,true)
        local tbArr={}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("arena_total"),true,3)
        sceneGame:addChild(dialog,3)

        local function callback(fn,data)
             local ret,sData=base:checkServerData(data)
             if ret==true then
                require "luascript/script/game/scene/gamedialog/expedition/expeditionDialog"
                local vrd=expeditionDialog:new()
                local vd = vrd:init(layerNum)
            end
        end
        socketHelper:expeditionGet(callback)

    elseif type=="rlt" then
        if closeFlag then
            G_closeAllCommonDialog()
        end
        relicVoApi:showMainDialog(layerNum,closeFlag)
    elseif type=="eu" then -- 远征商店
        if base.heroSwitch==0 or base.expeditionSwitch==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage13000"),30)
            do
                return
            end
        end

        local expeditionOpenLv=base.expeditionOpenLv or 25
        if playerVoApi:getPlayerLevel()<expeditionOpenLv then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("expeditionNotEnough",{expeditionOpenLv}),30)
            do return end
        end

         if closeFlag then
            G_closeAllCommonDialog()
        end

        require "luascript/script/game/scene/gamedialog/arenaDialog/arenaTotalDialog"
        local td=arenaTotalDialog:new()
        local tbArr={}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("arena_total"),true,3)
        sceneGame:addChild(dialog,3)

        local function callback(fn,data)
             local ret,sData=base:checkServerData(data)
             if ret==true then
                require "luascript/script/game/scene/gamedialog/expedition/expeditionDialog"
                local vrd=expeditionDialog:new()
                local vd = vrd:init(layerNum)

                local function reCallback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        require "luascript/script/game/scene/gamedialog/expedition/expeditionShopDialog"
                        local dialog=expeditionShopDialog:new()
                        local layer=dialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("expeditionShop"),true,layerNum+1)
                        sceneGame:addChild(layer,layerNum+1)
                        
                    end
                end

                socketHelper:expeditionGetshop(reCallback)
            end
        end
        socketHelper:expeditionGet(callback)
    elseif type=="gb" or type=="gs" or type=="gl" or type=="lc" or type=="lcv" then -- 充值
        if closeFlag then
            G_closeAllCommonDialog()
        end
        vipVoApi:showRechargeDialog(layerNum)
    elseif type=="ms" then--修理厂
        local function callback()
            require "luascript/script/game/scene/gamedialog/warDialog/tankDefenseDialog"
            local td=tankDefenseDialog:new(3)
            local tbArr={getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("fleetInfoTitle2"),true,layerNum)
            sceneGame:addChild(dialog,layerNum)
            td:tabClick(2)
        end
        if closeFlag then
            G_closeAllCommonDialog()
        end
        callback()
    elseif type=="du" or type=="sc" or type=="sz" then--造船厂
        if closeFlag then
            G_closeAllCommonDialog()
        end
        G_goto(GT_tankfactory, layerNum+1, 1)
    elseif type=="gc" then--改船厂
        G_goToDialog2New("tankTun",3,closeFlag)
    elseif type=="ad" then--军团捐献
        G_closeAllCommonDialog()
        --军团
        local bid=1
        local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
        if buildVo and buildVo.level<4 then --指挥中心5级开放军团
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_6"),30)
            do return end
        end
        if base.isAllianceSwitch==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_willOpen"),30)
            do return end
        end
        if base.isAllianceSkillSwitch==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_notOpen"),30)
            do return end
        end
        if allianceVoApi:isHasAlliance()==false then
            require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDialog"
            local td=allianceDialog:new(1,layerNum)
            G_AllianceDialogTb[1]=td
            local tbArr={getlocal("alliance_list_scene_list"),getlocal("alliance_list_scene_create")}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,layerNum)
            sceneGame:addChild(dialog,layerNum)
        else
            require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSkillDialog"
            local td=allianceSkillDialog:new(layerNum)
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_technology"),true,layerNum)
            sceneGame:addChild(dialog,layerNum)
        end
    elseif type=="hh" or type=="ld" then --贸易护航
		if closeFlag then
            G_closeAllCommonDialog()
        end
        alienWeaponVoApi:showDialog()

        local tabIdx = 0
        if type=="ld" then
            tabIdx = 1
        end
        alienWeaponTradeVoApi:showAlienWeaponTradeDialog(sceneGame,5,tabIdx)
    elseif type=="xf" then --消费钻石
        if closeFlag then
            G_closeAllCommonDialog()
        end
        -- mainUI:showAcAndNote()
        require "luascript/script/game/scene/gamedialog/activityAndNote/activityAndNoteDialog"
        local acAndNote = activityAndNoteDialog:new()
        local tbArr={getlocal("activity"),getlocal("dailyActivity_title"),getlocal("note")}
        local vd = acAndNote:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("activityAndNote_title"),true,3);
        sceneGame:addChild(vd,3);
    elseif type=="rr" or type=="rdt" or type == "da" then --任务
        if closeFlag then
            G_closeAllCommonDialog()
            layerNum = 3
        end
        taskVoApi:updateDailyTaskNum()
        require "luascript/script/game/scene/gamedialog/taskDialog"
        local td = taskDialog:new()
        local tbArr={getlocal("taskPage"),getlocal("dailyTaskPage")}
        if base.funmerge and base.funmerge==1 and base.checkfunmerge and base.checkfunmerge==true then
            tbArr={getlocal("taskPage"),getlocal("dailyTaskPage"),getlocal("task_tab3_title")}
        end
        local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("task"),true,dlayerNum)
        sceneGame:addChild(vd,layerNum)
        if type=="rdt" or type == "da" then -- 日常任务
            td:tabClick(1)
        end
    elseif type=="pl" or type=="pb" or type=="sj" or type=="pb2" then --飞机技能
        if closeFlag then
            G_closeAllCommonDialog()
        end
        planeVoApi:showMainDialog(4)
    elseif type=="bj" then --补给舰任务
        if closeFlag then
            G_closeAllCommonDialog()
        end
        tenderVoApi:showEnterDialog(4)
    elseif type=="ts" then --海域探索
        if closeFlag then
            G_closeAllCommonDialog()
        end
        alienWeaponVoApi:showDialog()
    elseif type=="yj" or type=="ys" then --异星武器进阶
        if closeFlag then
            G_closeAllCommonDialog()
        end
        G_goToDialog2New("alienWeapon",layerNum,true)
    elseif type=="hc" then --宝石合成
        if closeFlag then
            G_closeAllCommonDialog()
        end
        G_goToDialog2New("alienWeapon",layerNum,true)
    elseif type=="huizhang" or type=="hs" then --徽章
        if closeFlag then
            G_closeAllCommonDialog()
        end
        G_closeAllCommonDialog()
        playerVoApi:showPlayerDialog(1,layerNum,true)
    elseif type=="planeSkill" then --飞机技能
        if closeFlag then
            G_closeAllCommonDialog()
        end
        planeVoApi:showMainDialog(4)
    elseif type=="medalFuBen" or type=="hb" then--徽章副本
        if closeFlag then
            G_closeAllCommonDialog()
        end
        local openFlag,openLv = medalVoApi:isOpenMedal()
        if openFlag == 1 then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/accessoryNew/accessoryImage5.plist")
            medalVoApi:showMedalFuBenDialog(layerNum)
        elseif openFlag == 2 then--等级不足
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{openLv}),30)
        else--功能尚未开启
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("funcWillOpen"),30)
        end
    elseif type=="kj1" or type=="kj2" then--科技中心
        if closeFlag then
            G_closeAllCommonDialog()
        end
        local bid=3
        local dlayerNum=3
        local bType=8
        local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
        if buildVo and buildVo.status>=0 then
            
            require "luascript/script/game/scene/gamedialog/portbuilding/techCenterDialog"
            local td=techCenterDialog:new(bid,dlayerNum)
            local bName=getlocal(buildingCfg[bType].buildName)
            local tbArr={getlocal("building"),getlocal("startResearch")}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,bName.."("..G_LV()..buildVo.level..")",true,dlayerNum)
            sceneGame:addChild(dialog,dlayerNum)
            td:tabClick(1)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_"..tostring(bid-1)),30)
            do return end
        end
    elseif type=="jf" then--军团副本
        if closeFlag then
            G_closeAllCommonDialog()
        end
        if playerVoApi:getPlayerAid()==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_unitepower_tab1_lb5"),30,nil,true)
        else
            if base.isAllianceFubenSwitch==1 then
                require "luascript/script/game/scene/gamedialog/allianceDialog/allianceFuDialog"
                local td=allianceFuDialog:new(layerNum)
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_duplicate"),true,layerNum)
                sceneGame:addChild(dialog,layerNum)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_notOpen"),30)
            end
        end
    elseif type=="fz" then--海军方阵
        if closeFlag then
            G_closeAllCommonDialog()
        end
        if armorMatrixVoApi then
            local isCan=armorMatrixVoApi:canOpenArmorMatrixDialog(true)
            if isCan==true then
                local function showCallback()
                    if closeFlag then
                        G_closeAllCommonDialog()
                    end
                    armorMatrixVoApi:showArmorMatrixDialog(layerNum)--打开主界面
                    -- if index == 1 or index == 2 then
                    --     armorMatrixVoApi:showRecruitDialog(layerNum+1,index)--打开招募面板
                    -- end
                end
                armorMatrixVoApi:armorGetData(showCallback)
            end
        end
    elseif type=="sb" then--活动第二个页签
        if closeFlag then
            G_closeAllCommonDialog()
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/activityAndNoteDialog"
        local acAndNote = activityAndNoteDialog:new()
        local tbArr={getlocal("activity"),getlocal("dailyActivity_title"),getlocal("note")}
        local vd = acAndNote:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("activityAndNote_title"),true,3);
        acAndNote:tabClick(2)
        sceneGame:addChild(vd,3);
    elseif type=="aldo" then--前往军团海域
        local myAlliance = allianceVoApi:getSelfAlliance()
        if myAlliance == nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8012"),30)
            do return end
        end
        local areaX,areaY = allianceDomainVoApi:getAreaPos()
        if areaX== nil or areaY == nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8403"),30)
            do return end
        end
        if closeFlag then
            G_closeAllCommonDialog()
        end
        allianceDomainVoApi:createHandler(areaX,areaY)
    elseif type=="hj" then--前往涂装工厂
        if base.boatSkinSwitch==1 then
            if closeFlag then
                G_closeAllCommonDialog()
            end
            boatSkinVoApi:showCenterDialog(layerNum)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage180"),30)
        end
    elseif type=="lh" then--联合军演
        if closeFlag then
            G_closeAllCommonDialog()
        end
        unionDrillVoApi:showMainDialog(3)
    elseif type=="xy" then--幸运探宝
        if closeFlag then
            G_closeAllCommonDialog()
        end

        if supplyShopVoApi:checkSwitchOpen() == true then
            supplyShopVoApi:showMainDialog(3, 1)
        else
            if base.harmonyversion == 1 then
                require "luascript/script/game/scene/gamedialog/dailyDialogForHarmony"
                local dd = dailyDialogForHarmony:new()
                local tbArr={getlocal("harmony_lotteryCommon"),getlocal("harmony_lotterySenior")}
                local vd = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("harmony_daily_scene_title"),true,layerNum)
                sceneGame:addChild(vd,layerNum)
            else
                require "luascript/script/game/scene/gamedialog/dailyDialog"
                local dd = dailyDialog:new()
                local tbArr={getlocal("lotteryCommon"),getlocal("lotterySenior")}
                local vd = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("daily_scene_title"),true,layerNum)
                sceneGame:addChild(vd,layerNum)   
            end 
        end

    elseif type=="sg" then
        if closeFlag then
            G_closeAllCommonDialog()
        end
        if mainUI then
            if signTotalVoApi and signTotalVoApi:checkIfOpen() == true then
                mainUI:showSignTotalDialog()
            else
                if newGiftsVoApi:hasReward()==-1 then
                    mainUI:showSignDialog()
                else
                    mainUI:showNewGiftsDialog()
                end
            end
        end
    elseif type=="sj2" then
        if closeFlag then
            G_closeAllCommonDialog()
        end
        playerVoApi:showPlayerDialog(3,3)
    elseif type=="hz" then
        if closeFlag then
            G_closeAllCommonDialog()
        end
        G_goAllianceFunctionDialog("alliance_help",3)
    elseif type == "sa" then --AI部队第一个页签
        if closeFlag then
            G_closeAllCommonDialog()
        end
        AITroopsFleetVoApi:showDialog(layerNum)
    elseif type == "as" then --AI部队第二个页签
        if closeFlag then
            G_closeAllCommonDialog()
        end
        AITroopsFleetVoApi:showDialog(layerNum,2)
    elseif type == "zh" then -- 军团充能
        if closeFlag then
            G_closeAllCommonDialog()
        end
        allianceDomainVoApi:showMainDialog(layerNum+1)
    elseif type=="fg" or type=="fl" then
        G_closeAllCommonDialog()
        heroVoApi:showHeroGetDialog(layerNum,1)
    elseif type == "mz" then -- 内政官招募、意内政官或技能升级一次
        if closeFlag then
            G_closeAllCommonDialog()
        end
        if heroMinisterVoApi:isOpen() then
            local tabIndex = 0
            if type == "mz" then
                tabIndex = 2
            end
            heroVoApi:showHeroGetDialog(layerNum, tabIndex)
        end
    elseif type == "ms_minister" then -- 内政官招募、意内政官或技能升级一次
        if closeFlag then
            G_closeAllCommonDialog()
        end
        if heroMinisterVoApi:isOpen() then
            local tabIndex = 0
            -- if type == "mz" then
            --     tabIndex = 3
            -- end
            local function callback()
                require "luascript/script/game/scene/gamedialog/heroDialog/heroMinister/heroMinisterDialog"
                local td = heroMinisterDialog:new(layerNum + 1)
                local tabTb={getlocal("heroMiniSter_tab1"),getlocal("heroMiniSter_tab2"),getlocal("heroMiniSter_tab3"),getlocal("heroMiniSter_tab4")}
                local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("heroAdjutant_title"),true,layerNum+1)
                sceneGame:addChild(dialog, layerNum + 1)
                td:tabClick(tabIndex)
            end
            heroMinisterVoApi:getInitData(callback)
        end
    elseif type=="ft1" or type=="ft2" or type=="ft3" or type=="ft4" or type == "zzft1" or type == "ft5" then -- 飞艇相关的任务
        if closeFlag then
            G_closeAllCommonDialog()
        end
        if warAirShipVoApi:checkSysOpen(true) == false then
            do return end
        end

        if type == "ft1" then -- 飞艇系统中普通抽奖
            warAirShipVoApi:showGetDialog(layerNum)
        elseif type == "ft2" then -- 飞艇系统中高级抽奖
            warAirShipVoApi:showGetDialog(layerNum)
        elseif type == "zzft1" then -- 飞艇系统抽奖
            warAirShipVoApi:showGetDialog(layerNum)
        elseif type == "ft3" then -- 携带飞艇在世界地图作战
            mainUI:changeToWorld()
        elseif type == "ft4" then -- 任意飞艇科技升级
            warAirShipVoApi:showStrengDialog(nil, layerNum, 1)
        elseif type == "ft5" then -- 任意飞艇组装
            warAirShipVoApi:showStrengDialog(nil, layerNum, 2)
        end
    elseif type == "bb" then
        if closeFlag then
            G_closeAllCommonDialog()
        end
        if supplyShopVoApi:checkSwitchOpen() == true then
            supplyShopVoApi:showMainDialog(layerNum, 0)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage180"),28)
            do return end
        end
    elseif type == "eqp1" then
        if closeFlag then
            G_closeAllCommonDialog()
        end
        require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipDialog"
        local td=superEquipDialog:new(operatType,callBack,bType,masterId)
        local tbArr={getlocal("superEquip_tab_title_0"),getlocal("superEquip_tab_title_2"),getlocal("superEquip_tab_title_3"),getlocal("superEquip_tab_title_4"),getlocal("superEquip_tab_title_5")}
        if redEquipVoApi:isOpen()==true then
            table.insert(tbArr,getlocal("superEquip_tab_title_6"))
        end
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("superEquip_title"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    elseif type == "wq" then
        if closeFlag then
            G_closeAllCommonDialog()
        end
        require("luascript/script/game/gamemodel/infoStation/infoStationVoApi")
        infoStationVoApi:showMainDialog(layerNum)
    elseif type == "bjk1" or type == "bjk2" then
        if closeFlag then
            G_closeAllCommonDialog()
        end

        if G_checkSwitchOpen("tenderTechSwitch") == false then -- 开关没开
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage180"),28)
        elseif tenderVoApi:getLevel() < tenderTechVoApi:getConfig().NeedTenderLv then -- 等级不够
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_kjjh_lb_tipsLevelLimit", {tenderTechVoApi:getConfig().NeedTenderLv}),28)
        else
            if type == "bjk1" then
                tenderVoApi:showTechDialog(layerNum, 1)
            elseif type == "bjk2" then
                tenderVoApi:showTechDialog(layerNum)
            end

        end
    elseif type == "jl" then -- 军旅宿舍 出航码头
        if closeFlag then
            G_closeAllCommonDialog()
        end
        local function showCallBack()
            dormitoryVoApi:showDispatchDialog(layerNum+1)
        end
        dormitoryVoApi:showMainDialog(layerNum,showCallBack)
    elseif type == "ft" then -- 飞艇 生产
        if closeFlag then
            G_closeAllCommonDialog()
        end
        warAirShipVoApi:showGetDialog(layerNum)
    elseif type == "jzc" then -- 军装 抽奖
        if closeFlag then
            G_closeAllCommonDialog()
        end
        armyUniformVoApi:showBagDialog(layerNum, 0)
    elseif type == "gx" then -- 战机革新科技
        if closeFlag then
            G_closeAllCommonDialog()
        end
        planeZjgxVoApi:showMainDialog(layerNum)
    elseif type == "airs1" then -- 飞艇 强化
        if closeFlag then
            G_closeAllCommonDialog()
        end
        warAirShipVoApi:showStrengDialog(nil,layerNum,0,params.air or 1)
    elseif type == "shcj1" or type == "shcj2" then
        if coordinationCommandVoApi:checkSwitchOpen(true) and coordinationCommandVoApi:checkStarCountEnough(true) then
            if closeFlag then
                G_closeAllCommonDialog()
            end
            coordinationCommandVoApi:showMainDialog(layerNum)
        end
    elseif type == "zg" then -- 本周战争传记关卡通过第x关
        if closeFlag then
            G_closeAllCommonDialog()
        end
        warTaleVoApi:showLevelDialog(layerNum)
    elseif type == "tt" then -- 军装制作技术研究消耗时间达到x分钟
        if armyUniformTechVoApi:checkOpen(true) then
            local function callFunc()

            end
            if closeFlag then
                G_closeAllCommonDialog()
            end
            armyUniformTechVoApi:showMainDialog(layerNum, callFunc)
        end 
    elseif type == "zj1" or type == "zj2" or type == "zj3" or type == "zj4"then 
        if closeFlag then
            G_closeAllCommonDialog()
        end
        warTaleVoApi:showMainDialog(layerNum)
    elseif type == "fx" or type == "pd" or type == "sxf" then -- 双人成行活动

        local acVo = activityVoApi:getActivityVo("srcx")
        if acVo == nil or activityVoApi:isStart(acVo) == false then
            G_showTipsDialog(getlocal("acOver"))
        elseif acVo and acVo.acCfg.levelLimit > playerVoApi:getPlayerLevel() then
            G_showTipsDialog(getlocal("tactical_lvNotEnought", {acVo.acCfg.levelLimit}))
        else
            if closeFlag then
                G_closeAllCommonDialog()
            end
            
            require "luascript/script/game/gamemodel/activity/acSrcxVoApi"
            acSrcxVoApi:main(layerNum)
        end
    elseif type == "yn2" then
        if alienArmsVoApi:checkCanFight() then
            if closeFlag then
                G_closeAllCommonDialog()
            end
            alienArmsVoApi:showTowerMainDialog(layerNum)
        else
            G_showTipsDialog(getlocal("maintain"))
        end
    elseif type == "jj1" or type == "jj2" or type == "jj4" or type == "jj5" or type == "jj6" then
        if closeFlag then
            G_closeAllCommonDialog()
        end
        if type == "jj1" or type == "jj2" then
            mechaVoApi:showMainDialog(layerNum,true)
        elseif type == "jj4" or type == "jj5" or type == "jj6" then
            mechaGameVoApi:showMainDialog(layerNum)
        end
    elseif type == "xqkj" or type == "aic" then
        if closeFlag then
            G_closeAllCommonDialog()
        end
        warTechVoApi:showMainDialog(layerNum)
    elseif type == "gemsShop" then
        local tabIdx = nil
        if params and params.tabIdx then
            tabIdx = params.tabIdx
        end
        allShopVoApi:showAllPropDialog(layerNum, "gems", tabIdx)
    elseif type == "px" or type == "up" or type == "ws" or type == "drtw" or type == "drtu" or type == "drtp" or type == "drta" or type == "drtl" or type == "drtj" or type == "drtx" then -- 船坞改造厂任务 （px 炮筒洗练 up 武器升级 ws 任意武器解锁星星）
        if dockRefitVoApi:checkSwitch() == false or buildingVoApi:checkDiKuOpen()==false then -- 开关没开
            G_showTipsDialog(getlocal("resourceWar_lb4"))
            do return end
        end
        if closeFlag then
            G_closeAllCommonDialog()
        end
        if dockRefitVoApi:getOpenLv() > playerVoApi:getPlayerLevel() then -- 等级不足
            G_showTipsDialog(getlocal("newUI_speed_lb7", {dockRefitVoApi:getOpenLv()}))
            do return end
        end
        dockRefitVoApi:showMainDialog(layerNum)
    end
end

--任务跳转,taskCfg 一条任务的配置
function G_taskJumpTo(taskCfg,taskDialog)
    local taskVo=taskCfg
    if taskVo==nil or SizeOfTable(taskVo)==0 then
        do return end
    end
    local group=tonumber(taskVo.group)
    local dlayerNum=3
    
    -- if gloIndex==nil then
    --  gloIndex=0
    -- end
    -- gloIndex=gloIndex+1
    -- group=(gloIndex%21)
    -- if group==0 then
    --  group=21
    -- end
    -- group=6
    print("group",group)
    require "luascript/script/game/scene/gamedialog/taskDialog"
    local isShowPoint=true
    if group==1 or group==3 then
        --世界地图
        if mainUI:changeToWorld()==true then
            if taskDialog then
                taskDialog:close()
            end
        end
    elseif group==2 then
        --关卡界面，板子
        -- 参数为1时会先申请关卡科技数据, 参数为nil则不申请
        storyScene:setShow(1)
        dlayerNum=dlayerNum+1
        local sid=checkPointVoApi:getUnlockNum()
       --[[ require "luascript/script/game/scene/gamedialog/checkPointDialog"
        local cpd = checkPointDialog:new(sid)
        storyScene.checkPointDialog[1]=cpd
        local cd = cpd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("checkPoint"),true,dlayerNum)--]]
        
        -- require "luascript/script/game/scene/gamedialog/storyDialog/storyMapDialog"
        local storyMapDialog,checkPointTab=storyScene:getStoryMap(sid)
        local dialog=storyMapDialog:init(dlayerNum,checkPointTab)
        sceneGame:addChild(dialog,dlayerNum)
        if taskDialog then
            taskDialog:close()
        end
    elseif group==4 or group==5 or group==30 then
        --玩家信息
        if taskDialog then
            taskDialog:close()
        end
        local td = playerVoApi:showPlayerDialog(1,dlayerNum)
        if group==30 then
            td:tabClick(2)
        else
            td:tabClick(0)
        end
    elseif group==6 then
        --"指挥中心"
        if taskDialog then
            taskDialog:close()
        end
        local bid=1
        local bType=7
        local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
        local nameStr,requireValue = taskVoApi:getTaskInfoById(taskVo.sid,true)
        local taskFinishNeedLv
        if requireValue and requireValue > 0 then
            taskFinishNeedLv = requireValue
        end
        local ptb={bid=bid, isShowPoint=isShowPoint, taskFinishNeedLv=taskFinishNeedLv}
        G_goto(GT_build, dlayerNum, nil, ptb)
    elseif group==7 then
        --水晶工厂
        local bid=2
        local bType=5
        local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
        if buildVo and buildVo.status>=0 then
            if taskDialog then
                taskDialog:close()
            end
            local nameStr,requireValue = taskVoApi:getTaskInfoById(taskVo.sid,true)
            local taskFinishNeedLv
            if requireValue and requireValue > 0 then
                taskFinishNeedLv = requireValue
            end

            local ptb={bid=bid, isShowPoint=isShowPoint, taskFinishNeedLv=taskFinishNeedLv}
            G_goto(GT_build, dlayerNum, nil, ptb)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_"..tostring(bid-1)),30)
            do return end
        end
    elseif group==8 or group==9 or group==10 or group==11 then
        local bType
        if group==8 then --铁矿场
            bType=1
        elseif group==9 then --铝矿场
            bType=2
        elseif group==10 then --钛矿场
            bType=3
        elseif group==11 then --油井
            bType=4
        end
        local reqCfg=taskVo.require
        local buildVo=buildingVoApi:getBuildingVoByLevel(bType)
        local bName=getlocal(buildingCfg[bType].buildName)
        if buildVo==nil and buildingVoApi:isHasEmptyPort()==false then
            -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("no_empty_port",{bName}),30)
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("no_empty_port",{bName}),nil,dlayerNum+1)
            do return end
        end
        if taskDialog then
            taskDialog:close()
        end
        if reqCfg and (reqCfg[2] and reqCfg[2]==1) then
            mainUI:changeToMainLand()
            local x = G_VisibleSize.width-435-portScene.sceneSp:boundingBox().size.width
            local y = G_VisibleSize.height-portScene.sceneSp:boundingBox().size.height
            if bType == 4 then
               x = x + 100
               y = y + 300
            end
            portScene:focus(x,y)
        elseif buildVo and buildVo.status>0 then
            PlayEffect(audioCfg["build_audio_"..bType])
            local bid=buildVo.id
            local nameStr,requireValue = taskVoApi:getTaskInfoById(taskVo.sid,true)
            local taskFinishNeedLv
            if requireValue and requireValue > 0 then
                taskFinishNeedLv = requireValue
            end
            local ptb={bid=bid, isShowPoint=isShowPoint, taskFinishNeedLv=taskFinishNeedLv}
            local td=G_goto(GT_build, dlayerNum, nil, ptb)
            table.insert(G_CheckMem,td)
        else
            mainUI:changeToMainLand()
            local x = G_VisibleSize.width-435-portScene.sceneSp:boundingBox().size.width
            local y = G_VisibleSize.height-portScene.sceneSp:boundingBox().size.height
            if bType == 4 then
               x = x + 100
               y = y + 300
            end
            portScene:focus(x,y)
        end
    elseif group==12 or group==32 then
        --"科技中心"
        local bid=3
        local bType=8
        local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
        if buildVo and buildVo.status>=0 then
            if taskDialog then
                taskDialog:close()
            end
            local taskFinishNeedLv
            if group==32 and buildVo.status>0 then
                isShowPoint=false
            elseif group == 12 then
                local nameStr,requireValue = taskVoApi:getTaskInfoById(taskVo.sid,true)
                if requireValue and requireValue > 0 then
                    taskFinishNeedLv = requireValue
                end
            end
            local ptb={isShowPoint=isShowPoint, taskFinishNeedLv=taskFinishNeedLv}
            if group==32 and buildVo.status>0 then
                G_goto(GT_tech, dlayerNum, 1, ptb)
            else
                G_goto(GT_tech, dlayerNum, nil, ptb)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_"..tostring(bid-1)),30)
            do return end
        end
    elseif group==13 then
        --仓库
        local bid=4
        local bType=10
        local buildVo=buildingVoApi:getBuildingVoByLevel(bType)
        local reqCfg=taskVo.require
        if reqCfg and reqCfg[1] and reqCfg[1]==1 and reqCfg[2] and reqCfg[2]==1 then
            bid=4
        elseif reqCfg and reqCfg[1] and reqCfg[1]==2 and reqCfg[2] and reqCfg[2]==1 then
            if bid==4 then
                bid=5
            elseif bid==5 then
                bid=4
            end
        elseif buildVo then
            bid=buildVo.id
        end
        if buildVo==nil then
            buildVo=buildingVoApi:getBuildiingVoByBId(bid)
        end 
        if bid and buildVo and buildVo.status>=0 then
            if taskDialog then
                taskDialog:close()
            end
            local nameStr,requireValue = taskVoApi:getTaskInfoById(taskVo.sid,true)
            local taskFinishNeedLv
            if requireValue and requireValue > 0 then
                taskFinishNeedLv = requireValue
            end
            local ptb={bid=bid, isShowPoint=isShowPoint, taskFinishNeedLv=taskFinishNeedLv}
            G_goto(GT_build, dlayerNum, nil, ptb)
        elseif bid then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_"..tostring(bid-1)),30)
            do return end
        end
    elseif group==14 or group==15 or group==16 or group==17 or group==18 then
        --“坦克工厂”
        local bid=11
        local bType=6
        local buildVo=buildingVoApi:getBuildingVoByLevel(bType)
        local reqCfg=taskVo.require
        if reqCfg and reqCfg[1] and reqCfg[1]==1 and reqCfg[2] and reqCfg[2]==1 then
            bid=11
        elseif reqCfg and reqCfg[1] and reqCfg[1]==2 and reqCfg[2] and reqCfg[2]==1 then
            bid=12
        elseif buildVo then
            bid=buildVo.id
        end
        if buildVo==nil then
            buildVo=buildingVoApi:getBuildiingVoByBId(bid)
        end 
        if bid and buildVo and buildVo.status>=0 then
            if taskDialog then
                taskDialog:close()
            end
            local taskFinishNeedLv
            if group~=14 and buildVo.status>0 then
                isShowPoint=false
            elseif group == 14 then
                local nameStr,requireValue = taskVoApi:getTaskInfoById(taskVo.sid,true)
                if requireValue and requireValue > 0 then
                    taskFinishNeedLv = requireValue
                end
            end
            
            if group==14 or buildVo.status==0 then
                G_goto(GT_tankfactory, dlayerNum)
            else
                G_goto(GT_tankfactory, dlayerNum, 1)
            end
        elseif bid then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_"..tostring(bid-1)),30)
            do return end
        end
    elseif group==19 or group==20 or group==21 then
        --郊外场景
        if taskDialog then
            taskDialog:close()
        end
        mainUI:changeToMainLand()
    elseif group==22 then
        --配件
        if base.ifAccessoryOpen==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage6004"),30)
            do return end
        end
        if (playerVoApi:getPlayerLevel()<accessoryCfg.accessoryUnlockLv) then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{accessoryCfg.accessoryUnlockLv}),30)
            do return end
        end
        if taskDialog then
            taskDialog:close()
        end
        accessoryVoApi:showAccessoryDialog(sceneGame,dlayerNum)
    elseif group==23 then
        --配件
        if base.ifAccessoryOpen==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage6004"),30)
            do return end
        end
        if (playerVoApi:getPlayerLevel()<accessoryCfg.accessoryUnlockLv) then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{accessoryCfg.accessoryUnlockLv}),30)
            do return end
        end
        if taskDialog then
            taskDialog:close()
        end
        accessoryVoApi:showSupplyDialog(dlayerNum,true)
    elseif group==24 then
        --竞技场
        G_openArenaDialog(dlayerNum,taskDialog)
    elseif group==25 or group==26 or group==27 then
        --军团
        local bid=1
        local bType=7
        local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
        if buildVo and buildVo.level<5 then --指挥中心5级开放军团
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_6"),30)
            do return end
        end
        if base.isAllianceSwitch==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_willOpen"),30)
            do return end
        end
        if group==25 then --军团副本
            if base.isAllianceFubenSwitch==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_notOpen"),30)
                do return end
            end
        elseif group==26 then --军团科技
            if base.isAllianceSkillSwitch==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_notOpen"),30)
                do return end
            end
        elseif group==27 then --军团商店
            if base.ifAllianceShopOpen==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_notOpen"),30)
                do return end
            end
        end
        if taskDialog then
            taskDialog:close()
        end
        if allianceVoApi:isHasAlliance()==false then
            require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDialog"
            local td=allianceDialog:new(1,dlayerNum)
            G_AllianceDialogTb[1]=td
            local tbArr={getlocal("alliance_list_scene_list"),getlocal("alliance_list_scene_create")}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,dlayerNum)
            sceneGame:addChild(dialog,dlayerNum)
        else
            -- allianceEventVoApi:clear()
            -- local td=allianceExistDialog:new(1,dlayerNum)
            -- G_AllianceDialogTb[1]=td
            -- local tbArr={getlocal("alliance_info_title"),getlocal("alliance_function"),getlocal("alliance_list_scene_list")}
            -- local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,dlayerNum)
            -- sceneGame:addChild(dialog,dlayerNum)
            if group==25 then --军团副本
                require "luascript/script/game/scene/gamedialog/allianceDialog/allianceFuDialog"
                local td=allianceFuDialog:new(dlayerNum)
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_duplicate"),true,dlayerNum)
                sceneGame:addChild(dialog,dlayerNum)
            elseif group==26 then --军团科技
                require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSkillDialog"
                local td=allianceSkillDialog:new(dlayerNum)
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_technology"),true,dlayerNum)
                sceneGame:addChild(dialog,dlayerNum)
            elseif group==27 then --军团商店
                allianceShopVoApi:showShopDialog(dlayerNum)
            end
        end
    elseif group==28 then
        --充值
        if taskDialog then
            taskDialog:close()
        end
        vipVoApi:showRechargeDialog(dlayerNum+1)
    elseif group==29 then
        --每日高级抽奖
        if taskDialog then
            taskDialog:close()
        end
        if base.harmonyversion == 1 then
            require "luascript/script/game/scene/gamedialog/dailyDialogForHarmony"
            local dd = dailyDialogForHarmony:new()
            local tbArr={getlocal("harmony_lotteryCommon"),getlocal("harmony_lotterySenior")}
            local vd = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("harmony_daily_scene_title"),true,3)
            sceneGame:addChild(vd,3)
            dd:tabClick(1)
        elseif G_getBHVersion() ==2 or G_isKakao() == true then--版号版本或韩国平台直接是奖品兑换
            require "luascript/script/game/scene/gamedialog/dailyTwoDialog"
            local dd = dailyTwoDialog:new()
            local dailyTwo = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("dailyUseIt"),true,3);
            sceneGame:addChild(dailyTwo,3);
        else        
            require "luascript/script/game/scene/gamedialog/dailyDialog"
            local dd = dailyDialog:new()
            local tbArr={getlocal("lotteryCommon"),getlocal("lotterySenior")}
            local vd = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("daily_scene_title"),true,3);
            sceneGame:addChild(vd,3);
            dd:tabClick(1)  
        end
    elseif group==31 then
        --商店
        if taskDialog then
            taskDialog:close()
        end
        --[[require "luascript/script/game/scene/gamedialog/propDialog"
        local td=propDialog:new(dlayerNum)
        local tbArr={getlocal("bundle"),getlocal("market")}
        local tbArrSub={getlocal("resource"),getlocal("help4_t3"),getlocal("chestText"),getlocal("otherText")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,tbArrSub,nil,getlocal("prop"))
        sceneGame:addChild(dialog,dlayerNum)
        td:tabClick(1,false)--]]
        shopVoApi:showPropDialog(dlayerNum,nil,1)
    elseif group==40 then
        --将领招募
        G_goToDialog("jz",dlayerNum,true)
    elseif group==41 then
        --装备探索
        G_goToDialog("ht",dlayerNum+1,true)
    elseif group==42 then
        --异星武器 掠夺
        G_goToDialog("rob",dlayerNum,true)
    elseif group==43 then
        --异星武器 神秘海域
        G_goToDialog("explore",dlayerNum,true)
    elseif group==44 then
        --远征
        G_goToDialog("eb",dlayerNum+1,true)
    elseif group==45 then
        --超级装备
        G_goToDialog("fb",dlayerNum,true)
    elseif group==46 then
        --异星商店 
        G_goToDialog("rs",dlayerNum,true)
    elseif group==47 then
        --将领试炼 领取任务
        G_goToDialog("heroTrial",dlayerNum,true)
    elseif group==48 then
        --航空训练
        G_goToDialog("planeSkill",dlayerNum,true)
    elseif group==49 then
        --补给舰任务
        G_goToDialog("bj",dlayerNum,true)
    elseif group==50 then
        --军团海域
        G_goToDialog("aldo",dlayerNum,true)
    elseif group==51 then
        --徽章副本
        G_goToDialog("huizhang",dlayerNum,true)
    end

    local taskDesc=taskVoApi:getTaskInfoById(taskVo.sid,false)--true:name,false:desc
    if taskVo.type==4 then
        taskDesc=taskVoApi:getTaskInfoById(taskVo.sid,false,true)
    end
    local taskDescLb=GetTTFLabelWrap(taskDesc,25,CCSizeMake(580,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local lbHeight=taskDescLb:getContentSize().height
    local tipHeight=120
    if tipHeight<lbHeight+60 then
        tipHeight=lbHeight+60
    end
    local lbHeightPos=tipHeight/2+10
    local stPosY=tipHeight/2
    if base.newMainUi==1 then
        stPosY = stPosY - 30
    end
    require "luascript/script/componet/tipDialog"
    if base.allShowedCommonDialog==0 then
        stPosY=tipHeight/2+192
        if base.newMainUi==1 then
            stPosY = stPosY - 30
        end
        tipDialog:showTipsBar(sceneGame,ccp(320,stPosY-tipHeight),ccp(320,stPosY),taskDesc,tipHeight,11,nil,2,G_ColorYellow,lbHeightPos)
    else
        tipDialog:showTipsBar(sceneGame,ccp(320,stPosY-tipHeight),ccp(320,stPosY),taskDesc,tipHeight,11,nil,2,G_ColorYellow,lbHeightPos)
    end
end


-- closeFlag 是否关闭现在所有的板子 --index 第几个页签
function G_goToDialog2(type,layerNum,closeFlag,index,subIdx)
  	if closeFlag then
  		G_closeAllCommonDialog()
    end

    if type=="alliance" then
		if base.isAllianceSwitch==0 then
			smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alliance_willOpen"),nil,5)
			do
				return
			end
		end
		local flag=allianceVoApi:isHasAlliance()
        if flag==true then
    	 	if layerNum==nil then
    			layerNum=3
	    	end
			allianceEventVoApi:clear()
			require "luascript/script/game/scene/gamedialog/allianceDialogNew/allianceExistDialogNew"
			local td=allianceExistDialogNew:new(3)
			G_AllianceDialogTb[1]=td
			local tbArr={getlocal("alliance_info_title"),getlocal("alliance_function"),getlocal("alliance_list_scene_list")}
			local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,layerNum)
			sceneGame:addChild(dialog,layerNum)

			if td.showAllianceMember then
				td:showAllianceMember(3)
			end
			-- local tabCount=0
			-- if td.allTabs then
			-- 	tabCount=SizeOfTable(td.allTabs)
			-- end
			-- if tabCount>0 and index and index<=tabCount then
			-- 	if td.tabClick then
			-- 		td:tabClick(index-1)
			-- 	end
			-- 	local tab=td["playerTab"..index]
			-- 	if tab and tab.tabClick and subIdx then
			-- 		tab:tabClick(subIdx)
			-- 	end
			-- end
		end
	elseif type=="allianceActive" then
		local td=allianceActiveDialog:new()
		local title=getlocal("alliance_activie")
		local tbArr={getlocal("world_scene_info"),getlocal("alliance_activie_reward")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,title,true,layerNum)
		sceneGame:addChild(dialog,layerNum)
		if td.tabClick and index then
			td.tabClick(index)
		end
	elseif type=="armorMatrix" then
		if armorMatrixVoApi then
	        local isCan=armorMatrixVoApi:canOpenArmorMatrixDialog(true)
	        if isCan==true then
	            local function showCallback()
	                armorMatrixVoApi:showArmorMatrixDialog(layerNum)--打开主界面
	                if index == 1 or index == 2 then
		                armorMatrixVoApi:showRecruitDialog(layerNum+1,index)--打开招募面板
		            end
	            end
	            armorMatrixVoApi:armorGetData(showCallback)
	        end
	    end
	elseif type=="alienWeapon" then
		alienWeaponVoApi:showDialog()
    elseif type=="rankDialog" then
    	rankVoApi:clear()
        require "luascript/script/game/scene/gamedialog/rankDialog"
        local td=rankDialog:new()
        local tbArr={getlocal("RankScene_power"),getlocal("RankScene_star"),getlocal("military_rank_battlePoint")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("rank"),false,3)
        sceneGame:addChild(dialog,3)
    elseif type=="medal" then
    	medalVoApi:showMedalDialog(layerNum)
    elseif type=="hero" then --将领
    	if base.heroSwitch==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroSwitch_false"),30)
            do return end
        end
    	require "luascript/script/game/scene/gamedialog/heroDialog/heroTotalDialog"
        local td=heroTotalDialog:new(layerNum, true)
        local tbArr={}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("sample_build_name_12"),true,3)
        sceneGame:addChild(dialog,layerNum)

        require "luascript/script/game/scene/gamedialog/heroDialog/heroManagerDialog"
        local td=heroManagerDialog:new()
        local tbArr={}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("heroManage"),true,layerNum+1)
        sceneGame:addChild(dialog,layerNum+1)
    elseif type=="heroAdjutant" then --将领副官
    	if base.heroSwitch==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroSwitch_false"),30)
            do return end
        end
    	if heroAdjutantVoApi:isOpen() then
    		if closeFlag and activityAndNoteDialog then
	            activityAndNoteDialog:closeAllDialog()
	        end
	        local function openHeroTotalDialog( ... )
	            require "luascript/script/game/scene/gamedialog/heroDialog/heroTotalDialog"
	            local td=heroTotalDialog:new()
	            local tbArr={}
	            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("sample_build_name_12"),true,3)
	            sceneGame:addChild(dialog,layerNum)

	            local heroList = heroVoApi:getHeroList()
		      	local heroCount = SizeOfTable(heroList)
		      	if heroCount <= 0 then
		          	smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("heroAdjutant_notHeroTips"), 30)
		          	do return end
		      	end
		      	require "luascript/script/game/scene/gamedialog/heroDialog/heroAdjutantDialog"
		      	local td = heroAdjutantDialog:new(layerNum + 1)
		      	local dialog = td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("heroAdjutant_title"),true,layerNum+1)
		      	sceneGame:addChild(dialog, layerNum + 1)
	        end
	        if base.he==1 then
	            local equipLv=base.heroEquipOpenLv or 30
	            if playerVoApi:getPlayerLevel()>=equipLv and heroEquipVoApi and heroEquipVoApi.ifNeedSendRequest==true and heroEquipChallengeVoApi then
	                local function callbackHandler4(fn,data)
                    	local ret,sData=base:checkServerData(data)
		                if ret==true then
		                    if sData and sData.data.equip then
		                          heroEquipVoApi:formatData(sData.data.equip)
		                      end
		                      openHeroTotalDialog()
		                end
	                end
	                socketHelper:getHeroEquip(callbackHandler4)
	            else
	                openHeroTotalDialog()
	            end
	        else
	            openHeroTotalDialog()
	        end
	    else
	    	smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage36001"), 30)
	    	do return end
	    end
    end
end


--G_goToDialog2 方法中在未判断面板是否可以打开的情况下直接关闭所有现有面板不合适，而且关闭所有现有面板用G_closeAllCommonDialog()就可以了
function G_goToDialog2New(type,layerNum,closeFlag,index,subIdx)
    if type=="alliance" then
		if base.isAllianceSwitch==0 then
			smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alliance_willOpen"),nil,5)
			do
				return
			end
		end
		local flag=allianceVoApi:isHasAlliance()
        if flag==true then
    	 	if layerNum==nil then
    			layerNum=3
	    	end
			allianceEventVoApi:clear()
			require "luascript/script/game/scene/gamedialog/allianceDialogNew/allianceExistDialogNew"
			local td=allianceExistDialogNew:new(3)
			G_AllianceDialogTb[1]=td
			local tbArr={getlocal("alliance_info_title"),getlocal("alliance_function"),getlocal("alliance_list_scene_list")}
			local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,layerNum)
			sceneGame:addChild(dialog,layerNum)

			if td.showAllianceMember then
				td:showAllianceMember(3)
			end
			-- local tabCount=0
			-- if td.allTabs then
			-- 	tabCount=SizeOfTable(td.allTabs)
			-- end
			-- if tabCount>0 and index and index<=tabCount then
			-- 	if td.tabClick then
			-- 		td:tabClick(index-1)
			-- 	end
			-- 	local tab=td["playerTab"..index]
			-- 	if tab and tab.tabClick and subIdx then
			-- 		tab:tabClick(subIdx)
			-- 	end
			-- end
		end
	elseif type=="allianceActive" then
		local td=allianceActiveDialog:new()
		local title=getlocal("alliance_activie")
		local tbArr={getlocal("world_scene_info"),getlocal("alliance_activie_reward")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,title,true,layerNum)
		sceneGame:addChild(dialog,layerNum)
		if td.tabClick and index then
			td.tabClick(index)
		end
	elseif type=="armorMatrix" or type=="armor" then
		if armorMatrixVoApi then
	        local isCan=armorMatrixVoApi:canOpenArmorMatrixDialog(true)
	        if isCan==true then
	            local function showCallback()
	            	if closeFlag then
				  		G_closeAllCommonDialog()
				    end
	                armorMatrixVoApi:showArmorMatrixDialog(layerNum)--打开主界面
	                if index == 1 or index == 2 then
		                armorMatrixVoApi:showRecruitDialog(layerNum+1,index)--打开招募面板
		            end
	            end
	            armorMatrixVoApi:armorGetData(showCallback)
	        end
	    end
	elseif type=="alienWeapon" or type=="alienweapon" then
		if closeFlag then
	  		G_closeAllCommonDialog()
	    end
		alienWeaponVoApi:showDialog()
    elseif type=="rankDialog" then
    	rankVoApi:clear()
        require "luascript/script/game/scene/gamedialog/rankDialog"
        local td=rankDialog:new()
        local tbArr={getlocal("RankScene_power"),getlocal("RankScene_star"),getlocal("military_rank_battlePoint")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("rank"),false,3)
        sceneGame:addChild(dialog,3)
    elseif type=="superEquip" or type=="sequip" then
    	if base.superEquipSwitch~=1 or G_getBHVersion()==2 then
            do return end
        end
        local permitLevel = superEquipVoApi:getPermitLevel()
        -- 14级才能进入远
        if permitLevel and playerVoApi:getPlayerLevel()<permitLevel then
			-- smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("superEquip_building_not_permit",{permitLevel}),nil,3)
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{permitLevel}),30)
            do return end
        end

        if closeFlag then
	  		G_closeAllCommonDialog()
	    end

	    require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipFactoryDialog"
        local td=superEquipFactoryDialog:new()
        local tbArr={}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("sample_build_name_103"),true,3)
        sceneGame:addChild(dialog,layerNum)
        if index == nil then
            superEquipVoApi:showMainDialog(layerNum+1,2)
            if superEquipVoApi:checkIfCanGuid() == true then
                otherGuideMgr:showGuide(150)
            end
		end
		if index == 1001 then
			if superEquipVoApi:checkIfMasterIsOpen() == false then
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{superEquipVoApi:getMasterUnlockLv()}),30)
				do return end
			end
			require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipMasterListDialog"
			local td=superEquipMasterListDialog:new()
			local tbArr={}
			local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("superEquip_master"),true,layerNum+1)
			sceneGame:addChild(dialog,layerNum+1)
		end
    elseif type=="tankTun" then
    	--“改装坦克”
		G_gotoTankTuning(GT_tankTuning, layerNum, 1)
    elseif type=="heroinfo" then
		if base.heroSwitch==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroSwitch_false"),30)
            do return end
        end
        local hid=subIdx
    	local heroVo,heroIndex=heroVoApi:getHeroByHid(hid)
    	if heroVo==nil then
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage11002"),30)
    		do return end
    	end
    	if closeFlag then
	  		G_closeAllCommonDialog()
	    end

		heroVoApi:showHeroDetailsDialog(layerNum, nil, heroVo)

	elseif type=="personAvt" then --成就系统(坦克活动acYdczDialog中跳转成就系统页面用到，舰队暂时没有该活动)
        if closeFlag then
            G_closeAllCommonDialog()
        end
    	local openFlag,openLv=achievementVoApi:isOpen()
    	if openFlag~=1 then
    		if openFlag==0 then
        		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("achievement_noopen"),28)
			elseif openFlag==2 then
        		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("achievement_openlevel",{openLv}),28)
    		end
    		do return end
    	end
    	local avtId=index --成就线id
		local cfg=achievementVoApi:getAchievementCfg()
		if cfg.person[avtId]==nil then
			do return end
		end
		local moduleId=cfg.person[avtId].type
		local unlockFlag,openLv=achievementVoApi:getAvtModuleUnlockFlag(moduleId)
		if unlockFlag~=1 then --成就模块未解锁的话给出不跳转的原因
            local stateStr=""
            if unlockFlag==0 then
                stateStr=getlocal("achievement_willOpen")
            elseif unlockFlag==2 then
                stateStr=getlocal("alliance_unlock_str2",{openLv})
            elseif unlockFlag==3 then
                stateStr=getlocal("achievement_unlock_effectstr2",{openLv})
            end
    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),stateStr,28)
			do return end
		end
    	achievementVoApi:showAvtDetailDialog(1,avtId,layerNum,nil,subIdx)
    elseif type=="userkillrace" then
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
        if closeFlag then
	  		G_closeAllCommonDialog()
	    end
    	killRaceVoApi:showKillRaceDialog(layerNum)
    elseif type=="plane" then
    	G_goToDialog("pl", layerNum, true)
    elseif type=="overload" then
    	G_closeAllCommonDialog()
    	planeVoApi:showMainDialog(layerNum)
    elseif type=="badge" then
    	G_goToDialog2("medal", layerNum, true)
    elseif type=="component" then
    	G_closeAllCommonDialog()
    	tacticalVoApi:showMainDialog(layerNum)
    end
end

function G_goAllianceFunctionDialog(nameKey,layerNum)
	if nameKey==nil then
		return
	end
	if layerNum==nil then
		layerNum=3
	end
	local isOpen=false
	local flag=allianceVoApi:isHasAlliance()
	if flag==true then
		if nameKey=="alliance_duplicate" then --军团副本
			if base.isAllianceFubenSwitch==1 then
				isOpen=true
				require "luascript/script/game/scene/gamedialog/allianceDialog/allianceFuDialog"
				local td=allianceFuDialog:new(layerNum)
				local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_duplicate"),true,layerNum)
				sceneGame:addChild(dialog,layerNum)
			end
		elseif nameKey=="alliance_scene_event_title" then --军团事件
			isOpen=true
			require "luascript/script/game/scene/gamedialog/allianceDialog/allianceEventDialog"
			local td=allianceEventDialog:new(layerNum)
			local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_scene_event_title"),true,layerNum)
			sceneGame:addChild(dialog,layerNum)
		elseif nameKey=="alliance_help" then --军团协助
			if base.allianceHelpSwitch==1 then
				isOpen=true
				require "luascript/script/game/scene/gamedialog/allianceDialog/allianceHelpDialog"
				local td=allianceHelpDialog:new(layerNum)
				local tbArr={getlocal("alliance_help_tab1"),getlocal("alliance_help_tab2"),getlocal("alliance_help_tab3")}
				local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0,0,400,350),CCRect(168,86,10,10),tbArr,nil,nil,getlocal("alliance_help"),true,layerNum)
				sceneGame:addChild(dialog,layerNum)
			end
		elseif nameKey=="alliance_rebel_detail" then --叛军详情
	 		if base.isRebelOpen==1 then
	 			isOpen=true
	 			rebelVoApi:showMainDialog(layerNum)
	 		end
		elseif nameKey=="allianceShop" then --军团商店
			if base.ifAllianceShopOpen==1 then
				isOpen=true
				require "luascript/script/game/gamemodel/alliance/allianceShopVoApi"
	      		allianceShopVoApi:showShopDialog(layerNum)
			end
		elseif nameKey=="alliance_technology" then --军团科技
			if base.isAllianceSkillSwitch==1 then
				isOpen=true
				require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSkillDialog"
				local td=allianceSkillDialog:new(layerNum)
				local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("alliance_technology"),true,layerNum)
				sceneGame:addChild(dialog,layerNum)
			end
		elseif nameKey=="alliance_setGarrsion" then --驻防接收
			if base.isGarrsionOpen==1 then
				isOpen=true
				require "luascript/script/game/scene/gamedialog/allianceDialog/setGarrisonDialog"
				local td=setGarrsionDialog:new(layerNum)
				local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0,0,400,350),CCRect(168,86,10,10),nil,nil,nil,getlocal("alliance_setGarrsion"),true,layerNum)
				sceneGame:addChild(dialog,layerNum)
			end
		end
	end
	if isOpen==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("not_open"),30)
	end
end