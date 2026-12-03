
--剧情任务的voapi（开关控制、无等级限制、新手引导后即展示、每次打开面板重新请求数据、有任务完成后端需要推送）
chapterTaskVoApi={
    chapterIndex=nil,--当前任务章节
    taskProgress=nil,--任务完成进度
    synopsised =nil,--是否已经播放过剧情介绍 
    taskFinishedFlag = nil,--任务完成标识，用来标识是否有任务奖励可领取(1 有可领取 0无)，后端推送
    isInGuide = nil,--带有引导过程的任务，是否仍在引导过程中


    require "luascript/script/config/gameconfig/chaptertasksCfg",
    require "luascript/script/game/gamemodel/chapterTask/chapterTaskGuide",
}

--章节数量
function chapterTaskVoApi:getChapterNum()
    return SizeOfTable(chaptertasksCfg.chapterList)
end

--获取剧情任务数据
function chapterTaskVoApi:getData(callBack)
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.chaptertasks~=nil then
                self:update(sData.data.chaptertasks)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:getChapterTaskData(onRequestEnd)
end

--更新剧情任务数据
function chapterTaskVoApi:update(data)
    if data then
        if data.chap then--当前任务章节
            self.chapterIndex = data.chap
        end
        if data.taskinfo then--任务完成进度
            require "luascript/script/game/gamemodel/chapterTask/chapterTaskVo"
            self.taskProgress = {}
            for k,v in pairs(data.taskinfo) do
                if v then
                    local taskVo = chapterTaskVo:new()
                    taskVo:initWithData(v)
                    self.taskProgress[k] = taskVo
                end
            end
        end
        if data.isplay then--剧情结束标识
            self.synopsised = data.isplay
        end
        if data.clicklog then
            self.clicklog=data.clicklog --章节任务点击打点
        end
    end
end

-- 章节任务点击前往打点
function chapterTaskVoApi:needSendClk(idx)
    if self.clicklog and self.clicklog[idx] then
        local isClk=G_getCache("chapter_task_clk_idx"..self.chapterIndex.."_"..idx)
        if isClk and isClk=="success" then
            return false
        end
    end

    G_setCache("chapter_task_clk_idx"..self.chapterIndex.."_"..idx,"success")
    return true
end

function chapterTaskVoApi:getTaskVoByIndex(taskIndex)
    if self.taskProgress and taskIndex and self.taskProgress[taskIndex] then
        return self.taskProgress[taskIndex]
    end
    return nil
end

function chapterTaskVoApi:updateTaskPrpgress(taskData)
    if taskData then
        local taskType = taskData[1]
        local newValue = tonumber(taskData[2])
        local taskIndex = self:getTaskIndexByType(taskType)
        if taskIndex > 0 then
            local taskVo = self:getTaskVoByIndex(taskIndex)
            if taskVo then
                taskVo:resetProgress(newValue)
                self:updateTaskFinishedFlag()
                eventDispatcher:dispatchEvent("chapterTask.update")
            end
        end
    end
end

--增加任务进度 addValue 增加的进度/新进度 addCondition进度对应的条件
function chapterTaskVoApi:addTaskProgressByType(taskType,addValue,addCondition)
    print("~~~~~~~~~~~~addTaskProgressByType: ", taskType, addValue, addCondition)
    -- if addValue then
    --     print("aaa......", addValue[1], addValue[2])
    -- end
    if self:isShow() == false then
        do return end
    end
    local taskIndex = self:getTaskIndexByType(taskType)
    if taskIndex > 0 then
        local taskVo = self:getTaskVoByIndex(taskIndex)
        local taskCfg = self:getTaskCfgByIndex(taskIndex)
        if taskVo and taskCfg then
            local newValue
            if taskType=="jq20" or taskType=="jq22" or taskType=="jq24" 
                or taskType=="jq25" or taskType=="jq27" or taskType=="jq32" then
                newValue = addValue
            elseif taskType=="jq21" then
                local buildVo = buildingVoApi:getBuildingVoByLevel(6)
                if buildVo then
                    newValue = buildVo.level
                    if buildVo.status==2 then
                        newValue = buildVo.level+1
                    end
                end
            elseif taskType == "jq26" then--在装置车间中制造x个道具
                newValue=taskCfg.num[1]
            elseif taskType == "jq28" then--声望等级达到X级
                local lv,cur,next = playerVoApi:getHonorInfo()
                newValue=lv
            elseif taskType == "jq29" then--装备x个海兵方阵
                newValue=armorMatrixVoApi:getEquipedNum()
            elseif taskType == "jq30" then--拥有x个等级x的将领
                newValue=0
                local allHeroList=heroVoApi:getHeroList()
                for k,v in pairs(allHeroList) do
                    if v.level>=taskCfg.num[2] then
                        newValue = newValue + 1
                    end
                end
            elseif taskType == "jq33" then--装配x个强化等级为x的配件
                newValue=accessoryVoApi:getHigherLevelNums(taskCfg.num[2])
            elseif taskType == "jq35" then--参加x场军事演习
                newValue=taskVo:getProgress()+1
            elseif taskType == "jq36" then--xx科技等级提升至x级
                if "t"..addValue[1]==taskCfg.num[1] then
                    newValue=addValue[2]
                end
            elseif taskType == "jq37" then--xx资源矿等级提升至x级
                if addValue[1]==taskCfg.num[1] then
                    newValue=addValue[2]
                end
            elseif taskType == "jq38" then--指挥官等级达到{1}级
                newValue = playerVoApi:getPlayerLevel()
            elseif taskType == "jq6" then--jq6="生产{1}艘{2}级战舰"
                if taskCfg and addCondition then
                    local tId=(tonumber(addCondition) or tonumber(RemoveFirstChar(addCondition)))
                    if homeCfg.tankPosition[tId].level == taskCfg.num[2] then
                        newValue = addValue + taskVo:getProgress()
                    end
                end
            elseif taskType == "jq3" then--"挑战关卡第{1}关并胜利"
                local unlockNum=checkPointVoApi:getUnlockChapterNum()
                if unlockNum and unlockNum > taskCfg.num[1] then
                    newValue = 1
                end
            elseif taskType=="jq23" then--"拥有{1}个{2}级内矿建筑",
                local taskFinishNeedLv = taskCfg.num[2]
                local allBuildings = buildingVoApi:getAllBuildings()
                --先判断已解锁并且建筑完成的资源建筑有没有达到等级的
                newValue = 0
                for k,v in pairs(allBuildings) do
                    local blv=tonumber(v.level)
                    if v.status==2 then
                        blv=blv+1
                    end
                    if buildingVoApi:checkIsResource(v.id) == true and blv>=taskFinishNeedLv then
                        newValue = newValue + 1
                    end
                end
            elseif taskType == "jq8" then--jq8="任意{1}个科技达到{2}级",
                newValue = technologyVoApi:getHigherLevelNums(taskCfg.num[2])
            elseif taskType == "jq10" then--"统率等级达到{1}级",
                newValue = playerVoApi:getTroops()
            elseif taskType == "jq12" then--"任意{1}个指挥官技能达到{2}级",
                newValue = skillVoApi:getHigherLevelNums(taskCfg.num[2])
            elseif taskType == "jq16" then--"攻打{1}次补给线胜利"
                newValue = addValue +  taskVo:getProgress()
            elseif taskType == "jq17" then--"jq17"="拥有{1}个{2}级及以上的配件"
                newValue = accessoryVoApi:getHigherLevelNums(taskCfg.num[2])
            elseif taskType == "jq18" then--"jq18"="拥有{1}个{2}及以上品质的配件"
                newValue = accessoryVoApi:getHigherQualityNums(taskCfg.num[2])
            elseif taskType == "jq19" then--"挑战塔防{1}{2}并胜利"
                local targetChapterId=taskCfg.num[1]
                local diff=addValue>10000 and 2 or 1
                local curChapterId=TDSelectChapterVoApi:getLastChapterIdTb(diff)
                if curChapterId and curChapterId > targetChapterId then
                    newValue = addValue
                end
            else--军团相关
                local bid=1
                local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
                if buildVo and buildVo.level<5 then --指挥中心5级开放军团
                    do return end
                end
                if base.isAllianceSwitch==0 then
                    do return end
                end
                
                if taskType == "jq11" then--"加入军团"
                    if allianceVoApi:isHasAlliance()==true then
                        newValue = 1
                    else
                        newValue = 0
                    end
                else
                    if allianceVoApi:isHasAlliance()==false then
                        do return end
                    end
                    if taskType == "jq13" then--"军团互助{1}次"（不走这里了，后端直接推送）
                    elseif taskType == "jq14" then--"军团捐献{1}次",
                        newValue = addValue + taskVo:getProgress()
                    elseif taskType == "jq15" then--"攻打{1}次军团副本",
                        newValue = addValue + taskVo:getProgress()
                    end
                end
            end
            if newValue then
                taskVo:resetProgress(newValue)
                self:updateTaskFinishedFlag()
                eventDispatcher:dispatchEvent("chapterTask.update")
            end
        end
    end
end

--是否显示剧情任务入口图标
function chapterTaskVoApi:isShow()
    if newGuidMgr:canShowChapterBtn() == false then
        return false
    end
    if base.chapterTask == 1 and self.chapterIndex and self.chapterIndex <= self:getChapterNum() then
        return true
    end
    return false
end

function chapterTaskVoApi:getChapterIndex()
    return self.chapterIndex
end

function chapterTaskVoApi:setChapterIndex(chapterIndex)
    self.chapterIndex=chapterIndex
end

function chapterTaskVoApi:getChapterTaskCfg_sort(chapterId)
    chapterId=chapterId or chapterTaskVoApi:getChapterIndex()
    local cfgTb=self:getChapterTaskCfg(chapterId)

    if chapterId>chapterTaskVoApi:getChapterIndex() then
        return cfgTb
    end

    cfgTb=G_clone(cfgTb)
    for k,v in pairs(cfgTb) do
        local taskState = self:getTaskFinishState(v.index)
        if taskState==1 then
            cfgTb[k].sortIdx=10000+v.index*-1
        elseif taskState==0 then
            cfgTb[k].sortIdx=100+v.index*-1
        else
            cfgTb[k].sortIdx=v.index*-1
        end
    end

    local function sortFun(a,b)
        if a and b then
            return a.sortIdx>b.sortIdx
        end
    end
    table.sort(cfgTb, sortFun)

    return cfgTb
end

function chapterTaskVoApi:getChapterTaskCfg(chapterId)
    local curIdx=chapterId or self.chapterIndex
    local cfg=nil
    if curIdx and chaptertasksCfg.taskList[curIdx] then
        cfg=chaptertasksCfg.taskList[curIdx]
    end
    if G_checkSwitchOpen("chapterTaskTD")==true and cfg then
        for k,v in pairs(cfg) do
            if v.type=="jq19" then
                table.remove(cfg, k)
                return cfg
            end
        end
    end
    return cfg
end

-- 如果塔防开关关闭，tv的cell索引需要对应下，跳过塔防任务
function chapterTaskVoApi:getIdx()
end

--获取某章节中任务数量
function chapterTaskVoApi:getChapterTaskNum()
    local chapterCfg = self:getChapterTaskCfg()
    if chapterCfg then
        return SizeOfTable(chapterCfg)
    end
    return 0
end

function chapterTaskVoApi:getTaskCfgByIndex(taskIndex,curIdx)
    local chapterCfg = self:getChapterTaskCfg()
    if curIdx then
        chapterCfg = self:getChapterTaskCfg(curIdx)
    end
    if taskIndex and chapterCfg[taskIndex] then
        return chapterCfg[taskIndex]
    end
    return nil
end

function chapterTaskVoApi:getTaskIndexByType(taskType)
    local chapterCfg = self:getChapterTaskCfg()
    if chapterCfg then
        for k,v in pairs(chapterCfg) do
            if v and v.type == taskType then
                return k
            end
        end
    end
    return 0
end

function chapterTaskVoApi:getChapterReward()
    return FormatItem(chaptertasksCfg.chapterList[self.chapterIndex].r,nil,true)
end

function chapterTaskVoApi:getChapterMaxStep()
    if self.chapterIndex==16 then
        return 3
    else
        return chaptertasksCfg.chapterList[self.chapterIndex].section
    end
end

--刷新是否有可领奖任务标识
function chapterTaskVoApi:updateTaskFinishedFlag()
    local can = self:checkIfRewardCanGet()
    local flag = can == true and 1 or 0
    if self.taskFinishedFlag == nil or self.taskFinishedFlag ~= flag then
        self.taskFinishedFlag = flag
    end
    --刷新剧情任务入口红点
    if mainUI and mainUI.updateChapterTask then
        mainUI:updateChapterTask(can)
    end
end

function chapterTaskVoApi:getTaskMaxProgressByCfg(taskCfg)
    if taskCfg and (taskCfg.type == "jq3" or taskCfg.type == "jq11") then
        return 1
    elseif taskCfg and (taskCfg.type == "jq36" or taskCfg.type == "jq37") then
        return taskCfg.num[2]
    end
    return taskCfg.num[1]
end

function chapterTaskVoApi:getBtnTask(param)
    
    if param == true then
        chapterTaskVoApi:setCurIdx(chapterTaskVoApi:getChapterIndex())
    end
    local sortTb=self:getChapterTaskCfg_sort()
    local idx=0
    for k,v in pairs(sortTb) do
        if v.sortIdx>50 and v.sortIdx<200 then
            idx=idx==0 and k or idx
        end
    end
    -- G_dayin(sortTb)
    if idx>0 then
        return sortTb[idx]
    end
end

--任务完成状态 0 未完成 1 已完成 2 已领奖
function chapterTaskVoApi:getTaskFinishState(taskIndex)
    local taskVo = self:getTaskVoByIndex(taskIndex)
    if taskVo then
        if taskVo:isGetReward() == true then
            return 2--已领奖
        end
        local taskCfg = self:getTaskCfgByIndex(taskIndex)
        if taskCfg then
            local max = self:getTaskMaxProgressByCfg(taskCfg)
            
            local proNum=taskVo:getProgress()
            if taskCfg.type=="jq28" then
                proNum=playerVoApi:getHonorInfo()
            elseif taskCfg.type=="jq38" then
                proNum=playerVoApi:getPlayerLevel()
            end
            if proNum >= max then
                return 1--已完成
            end
        end
    end
    return 0
end

--是否有奖励可以领取
function chapterTaskVoApi:checkIfRewardCanGet()
    local num = self:getChapterTaskNum()
    if num > 0 then
        local allFinished = true
        local state = 0
        for i=1,num do
            state = self:getTaskFinishState(i)
            if state == 1 then
                do return true end
            elseif state == 0 then
                allFinished = false
            end
        end
        if allFinished == true then
            return true
        end
    end
    return false
end

--是否所有的任务都完成
function chapterTaskVoApi:checkIfTaskFinishedAll()
    local num = self:getChapterTaskNum()
    if num > 0 then
        for i=1,num do
            if self:getTaskFinishState(i) == 0 then
                return false
            end
        end
        return true
    end
    return false
end

--剧情任务面板
function chapterTaskVoApi:showDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/chapterTask/chapterTaskDialog"
    local td=chapterTaskDialog:new()
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("chapterTask_title"),true)
    sceneGame:addChild(dialog,layerNum)
end

--点击入口图标打开剧情任务
function chapterTaskVoApi:showDialogByClick(layerNum)
    if layerNum == nil then
        layerNum = 4
    end
    if self.synopsised and self.synopsised == 1 then           
        self:showDialog(layerNum)
    else
        self:showSynopsisDialog(layerNum)
    end
end

--剧情内容介绍面板(关闭该面板后要直接打开任务小面板)
function chapterTaskVoApi:showSynopsisDialog(layerNum,waitTime,gameOver)
    if layerNum == nil then
        layerNum = 4
    end
    require "luascript/script/game/scene/gamedialog/chapterTask/chapterSynopsisDialogNew"
    local td=chapterSynopsisDialogNew:new()
    local dialog=td:init(layerNum,waitTime,gameOver)
    sceneGame:addChild(dialog,layerNum)
end

function chapterTaskVoApi:gotoModelByType2(taskCfg,layerNum)
    local taskType=taskCfg.type
    if layerNum == nil then
        layerNum = 3
    end

    if taskType == "jq24" then
        G_goto(GT_build, layerNum, nil, {bid=6})
    elseif taskType == "jq26" then --装置车间
        local bName=getlocal(buildingCfg[9].buildName)
        require "luascript/script/game/scene/gamedialog/portbuilding/workshopDialog"
        local td=workshopDialog:new(6)
        local tbArr={getlocal("buildingTab"),getlocal("startProduceProp"),getlocal("chuanwu_scene_process")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,bName,true,3)
        sceneGame:addChild(dialog,3)
        td:tabClick(1)
    elseif taskType == "jq1"  or taskType == "jq20" then
        G_goto(GT_build, layerNum, nil, {bid=1})
    elseif taskType == "jq29" then
        G_goToDialog("fz", layerNum, true)
    elseif taskType == "jq32" then
        G_goto(GT_build, layerNum, nil, {bid=13})
    elseif taskType == "jq35" then
        G_goToDialog("mb", layerNum, false)
    elseif taskType == "jq2" or taskType == "jq6" or taskType == "jq21" then--jq2="任一造船厂达到{1}级",jq6="生产{1}艘{2}级战舰"
        --“坦克工厂”
        local bid=11
        local bType=6
        local buildVo=buildingVoApi:getBuildingVoByLevel(bType)
        if buildVo==nil then
            buildVo=buildingVoApi:getBuildiingVoByBId(bid)
        else
            bid=buildVo.id
        end 
        if bid and buildVo and buildVo.status>=0 then
            if taskType == "jq6" then
                G_goto(GT_tankfactory, layerNum, 1)
            else
                G_goto(GT_tankfactory, layerNum, 0)
            end
        elseif bid then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_"..tostring(bid-1)),30)
        end
    elseif taskType == "jq3" then--"挑战关卡{1}关并胜利",
        G_goToDialog("cn",math.max(layerNum,4))
    elseif taskType == "jq4" or taskType == "jq22" then--"仓库达到{1}级",
        --仓库
        local bid=4
        local bType=10
        local buildVo=buildingVoApi:getBuildingVoByLevel(bType)
        if buildVo==nil then
            buildVo=buildingVoApi:getBuildiingVoByBId(bid)
        else
            bid=buildVo.id
        end 
        if bid and buildVo and buildVo.status>=0 then
            -- local nameStr,requireValue = taskVoApi:getTaskInfoById(taskVo.sid,true)
            -- local taskIndex = self:getTaskIndexByType(taskType)
            -- local taskCfg = self:getTaskCfgByIndex(taskIndex)
            -- local taskFinishNeedLv = taskCfg.num[1]
            
            -- local ptb={bid=bid, isShowPoint=true, taskFinishNeedLv=taskFinishNeedLv}
            -- G_goto(GT_build, layerNum, nil, ptb)
            G_goto(GT_build, layerNum, nil, {bid=bid})
        elseif bid then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_"..tostring(bid-1)),30)
            do return end
        end
    elseif taskType == "jq5" or taskType == "jq23" then--"拥有{1}个{2}级内矿建筑",
        local taskIndex = self:getTaskIndexByType(taskType)
        local taskCfg = self:getTaskCfgByIndex(taskIndex)
        local taskFinishNeedLv = taskCfg.num[2]
        local allBuildings = buildingVoApi:getAllBuildings()
        --先判断已解锁并且建筑完成的资源建筑有没有达到等级的
        for k,v in pairs(allBuildings) do
            if tonumber(v.status)==1 then
                if v.level>0 and v.type~=-1 and v.type~=9 then
                    if buildingVoApi:checkIsResource(v.id) == true and tonumber(v.level)<taskFinishNeedLv then
                        local ptb={bid=v.id}
                        G_goto(GT_build, layerNum, nil, ptb)
                        do return end
                    end
                end 
            end
        end

        local buildVo=buildingVoApi:getBuildingVoByBtype(7)[1]
        local jsAreas= homeCfg.pIndexArrayByLevel
        for k,v in pairs(jsAreas) do
            if k<=buildVo.level then
                for i=1,#v do
                    local tmpBuild=allBuildings[tonumber(v[i])]
                    if tmpBuild.status == 0 and buildingVoApi:checkIsResource(tmpBuild.id) == true then --指挥中心达到等级，解锁资源空地
                        require "luascript/script/game/scene/gamedialog/resourceBuildDialog"
                        local td=resourceBuildDialog:new(tmpBuild.id)
                        local tbArr={}

                        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("resourceBuilding"),true)
                        sceneGame:addChild(dialog,layerNum)
                        do return end
                    end
                end
            end
        end
    elseif taskType == "jq7" or taskType == "jq8" or taskType == "jq25" or taskType == "jq36" then--jq7="科技中心达到{1}级",jq8="任意{1}个科技达到{2}级",
        --"科技中心"
        local bid=3
        local bType=8
        local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
        if buildVo and buildVo.status>=0 then
            local isShowPoint,taskFinishNeedLv=nil,nil
            if taskType == "jq7" then
                isShowPoint = true

                local taskIndex = self:getTaskIndexByType(taskType)
                local taskCfg = self:getTaskCfgByIndex(taskIndex)
                taskFinishNeedLv = taskCfg.num[1]
            end

            -- local ptb={isShowPoint=isShowPoint, taskFinishNeedLv=taskFinishNeedLv}
            local ptb=nil
            if taskType == "jq8" or taskType == "jq36" then
                G_goto(GT_tech, layerNum, 1, ptb)
            else
                G_goto(GT_tech, layerNum, nil, ptb)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_"..tostring(bid-1)),30)
            do return end
        end
    elseif taskType == "jq9" or taskType == "jq27" then--"稀土工厂达到{1}级",
        --水晶工厂
        local bid=2
        local bType=5
        local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
        if buildVo and buildVo.status>=0 then
            -- local taskIndex = self:getTaskIndexByType(taskType)
            -- local taskCfg = self:getTaskCfgByIndex(taskIndex)
            -- taskFinishNeedLv = taskCfg.num[1]

            -- local ptb={bid=bid, isShowPoint=true, taskFinishNeedLv=taskFinishNeedLv}
            -- G_goto(GT_build, layerNum, nil, ptb)
            G_goto(GT_build, layerNum, nil, {bid=bid})
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_"..tostring(bid-1)),30)
            do return end
        end
    elseif taskType == "jq10" then--"统率等级达到{1}级",
        --"提升统率"
        playerVoApi:showPlayerDialog(1,layerNum,true)
    elseif taskType == "jq12" then--"任意{1}个指挥官技能达到{2}级",
        G_goToDialog("playerSkill",layerNum,false)
    elseif taskType == "jq16" then--"攻打{1}次补给线胜利",
        G_goToDialog("ab",layerNum,false)
    elseif taskType == "jq17" or taskType == "jq18" then--"jq17"="拥有{1}个{2}级及以上的配件","jq18"="拥有{1}个{2}及以上品质的配件",
        G_goToDialog("au",layerNum,false)
    elseif taskType == "jq19" then
        TDSelectChapterVoApi:showDialog(taskCfg.num[1])
    elseif taskType == "jq28" then
        G_goToDialog("honors", layerNum, false)
    elseif taskType == "jq30" then
        G_goToDialog2("hero", layerNum, false)
    elseif taskType == "jq37" then
        E_moveTo(portScene.clayer, ccp(-1325,0), 0.8)
    elseif taskType == "jq38" then
        G_goToDialog("rr", layerNum, false)
    elseif taskType == "jq31" or taskType=="jq34" then
        G_goToDialog("pp", layerNum, false)
    else--军团相关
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
        if allianceVoApi:isHasAlliance()==false then
            if taskType == "jq11" then
                local function showDialog()
                    require "luascript/script/componet/joinAllianceSmallDialog"
                    local sDialog = joinAllianceSmallDialog:new()
                    sDialog:init(3)
                end
                
                local reset = allianceVoApi:IfNeedResetRecommendList()
                if reset == true then
                    allianceVoApi:resetRecommendList(showDialog)
                else
                    showDialog()
                end
            else
                require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDialog"
                local td=allianceDialog:new(1,layerNum)
                G_AllianceDialogTb[1]=td
                local tbArr={getlocal("alliance_list_scene_list"),getlocal("alliance_list_scene_create")}
                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_list_scene_name"),true,layerNum)
                sceneGame:addChild(dialog,layerNum)
            end
            do return end
        end
        if taskType == "jq11" then--"加入军团",
            --已加入军团任务完成
        elseif taskType == "jq13" then--"军团互助{1}次",
            G_goAllianceFunctionDialog("alliance_help",layerNum)
        elseif taskType == "jq14" then--"军团捐献{1}次",
            G_goToDialog("ad",layerNum,false)
        elseif taskType == "jq15" then--"攻打{1}次军团副本",
            G_goToDialog("jf",layerNum,false)
        end
    end
end

function chapterTaskVoApi:gotoModelByType(taskCfg,layerNum,jump)
    require "luascript/script/game/gamemodel/chapterTask/chapterTaskGuide"

    local taskType=taskCfg.type
    local buildTb={
        jq6={11}, -- 生产M艘N级战舰
        jq8={3}, -- 任意M个科技达到N级
        -- jq13={7}, -- 军团协助他人X次
        -- jq14={7}, -- 军团捐献X次
        jq16={14}, -- 攻打X次补给线胜利
        jq17={101}, -- 装配M个N级及以上的配件
        jq19={113}, -- 挑战塔防{难度}第{1}关并胜利
        jq21={11}, --造船厂
        jq22={4}, --仓库
        jq24={6}, -- 装置车间
        jq25={3}, -- 科技中心
        -- jq26={6}, -- 在装置车间中制造x个道具
        jq27={2}, -- 稀土工厂
        jq29={105}, -- 装备x个海兵方阵
        jq30={9}, -- 拥有x个等级x的将领
        jq32={13}, -- 改船厂
        jq35={14}, -- 参加x场军事演习
        jq36={3}, -- xx科技等级提升至x级
        jq3={"RankScene"}, -- 挑战关卡第X关并胜利
        jq20={1}, --主基地
        jq37={"mine"}, -- xx资源矿等级提升至x级
        jq23={"mine"}, -- 拥有M个N级及以上的资源矿
        jq38={"cmdLv"},--指挥官等级达到{1}级
        jq28={"honorLevel"}, -- 声望等级达到X级
        jq31={"WorldMap"}, -- 世界地图采集任意资源x次
        jq34={"WorldMap"}, -- 世界地图采集xx任意资源
        jq10={"playerDialog"}, -- 统率等级达到X级
        jq12={"playerDialog"}, -- 任意M个指挥官技能达到N级
        jq11={7}, -- 加入军团

    }
    -- local otherTb={
    --     jq3={4}, -- 挑战关卡第X关并胜利
    --     jq10={4}, -- 统率等级达到X级
    --     jq11={4}, -- 加入军团
    --     jq12={4}, -- 任意M个指挥官技能达到N级
    --     jq28={4}, -- 声望等级达到X级
    --     jq31={4}, -- 世界地图采集任意资源x次
    --     jq34={4}, -- 世界地图采集xx任意资源
    --     jq37={4}, -- xx资源矿等级提升至x级
    -- }
    if buildTb[taskType] then
        if taskType == "jq36" then --科技升级任务，只指引一次
            if G_getCache("taskGuide_jq36") == "" or G_getCache("taskGuide_jq36") == "0" or G_getCache("taskGuide_jq36") == "1" then
                local buildId=buildTb[taskType][1]
                chapterTaskGuide:toNextStep(taskCfg, buildId, nil, jump)
                G_setCache("taskGuide_jq36",1)
            else
                self:gotoModelByType2(taskCfg,layerNum)
            end
        else
            local buildId=buildTb[taskType][1]
            chapterTaskGuide:toNextStep(taskCfg, buildId, nil, jump)
        end
    else
        self:gotoModelByType2(taskCfg,layerNum)
    end
end

--领取当前章节某任务的奖励 taskIndex 第几个任务  taskIndex==nil 领取总奖励
function chapterTaskVoApi:getTaskReward(taskIndex,callBack)
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            --添加获得的奖励
            local rewardNum = 0
            if sData and sData.data then
                if sData.data.r then
                    local reward=FormatItem(sData.data.r)
                    for k,v in pairs(reward) do
                        if v.type ~= "u" then
                            if v.type=="h" then
                            else
                                G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
                            end
                        end
                        rewardNum = rewardNum + 1
                    end
                    G_showRewardTip(reward,true)
                end
                if sData.data.chaptertasks~=nil then
                    self:update(sData.data.chaptertasks)
                end
            end
            local gameOver = false
            if self.chapterIndex > self:getChapterNum() then--所有任务都完成，删除剧情任务入口图标
                gameOver = true
            else
                self:updateTaskFinishedFlag()
            end

            if callBack then
                callBack(gameOver)
            end

            if mainUI and mainUI.updateChapterTask then
                mainUI:updateChapterTask(can)
            end
        end
    end
    local cmd
    if taskIndex then
        cmd = "chaptertasks.main.treward"
    else
        cmd = "chaptertasks.main.creward"
    end
    socketHelper:getChapterTaskReward(cmd, taskIndex, onRequestEnd)
end

--完成剧情介绍
function chapterTaskVoApi:finishSynopsis(callBack,curIdx)
    if self.chapterIndex == nil or self.chapterIndex > self:getChapterNum() then
        do return end
    end
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self.synopsised = 1
            if callBack then
                callBack()
            end
            if mainUI and mainUI.updateChapterTask then
                mainUI:updateChapterTask(can)
            end
        end
    end
    socketHelper:finishChapterTaskSynopsis(self.chapterIndex,onRequestEnd)
    -- socketHelper:finishChapterTaskSynopsis(curIdx,onRequestEnd)
end

function chapterTaskVoApi:setGuideState(state,task,step)
    self.isInGuide = state
    self.curTask = task
    self.curStep = step
end

--无特殊情况时用true 或 false  指引到最后一步后的状态为end，end状态调用stop后为false
function chapterTaskVoApi:getGuideState()
    if self.curTask ~= nil then
    end
    if self.isInGuide ~= nil then
        return self.isInGuide,self.curTask,self.curStep
    end
    return false
end

function chapterTaskVoApi:startCurStep(idx)
    local state,taskCfg,step = self:getGuideState()
    if step == nil then
        step = 1
    end
    if idx then  --此处设置的idx会在chapterTaskGuide中获取，对应chapterTaskGuidePosCfg的索引。只有需要指引非章节任务时需要特别设置
        self:setCurIdx(idx)
    end
    if state == true then
        chapterTaskGuide:toNextStep(taskCfg,bid,step)
    else
        chapterTaskGuide:toNextStep(nil,nil,nil,nil)
    end
end

function chapterTaskVoApi:stopCurStep()
    chapterTaskGuide:toNextStep(nil,nil,nil,nil)
    chapterTaskVoApi:setGuideState(false,nil,nil)
end

function chapterTaskVoApi:setCurIdx(idx)
    self.curIdx = idx
end

function chapterTaskVoApi:getCurIdx()
    return self.curIdx
end

-- 获取章节任务名称字符串
-- isCur：是否是当前正在进行的章节
function chapterTaskVoApi:getChapterTaskNameStr(taskCfg,taskVo,isCur)
    local progress = 0 -- 进度
    if taskVo then
        progress = taskVo:getProgress()
    end
    local taskNum = chapterTaskVoApi:getTaskMaxProgressByCfg(taskCfg)
    if taskCfg.type=="jq19" then
        taskNum=1
        progress=tonumber(progress)>=tonumber(taskCfg.num[1]) and 1 or 0
    end
    progress=isCur and progress or taskNum
    local curNum=math.min(progress,taskNum)
    if taskCfg.type=="jq28" then
        curNum=math.min(playerVoApi:getHonorInfo(),taskNum)
    elseif taskCfg.type=="jq38" then
        curNum=math.min(playerVoApi:getPlayerLevel(),taskNum)
    end

    local taskParam = taskCfg.num
    if taskCfg.type == "jq3" then
        local chapterNum = checkPointVoApi:getChapterNum()
        local index = taskCfg.num[1]
        local k1=math.ceil(index/chapterNum)
        local k2=index%chapterNum
        if k2==0 then
            k2=chapterNum
        end
        taskParam = {k1,k2}
    elseif taskCfg.type == "jq6" then
        taskParam = {taskCfg.num[1], getlocal("serverCompetition_ship_color_"..taskCfg.num[2])}
    elseif taskCfg.type == "jq18" then
        taskParam = {taskCfg.num[1], getlocal("serverCompetition_ship_color_"..taskCfg.num[2])}
    elseif taskCfg.type == "jq19" then
        local chapterId=taskCfg.num[1]
        local chapterName=getlocal("td_sel_lb"..chapterId)
        local diffStr=chapterId>10000 and getlocal("td_lb11") or getlocal("td_lb10")
        taskParam = {diffStr, chapterName}
    elseif taskCfg.type == "jq34" then
        taskParam = {FormatNumber(taskCfg.num[1])}
    elseif taskCfg.type == "jq36" then
        local techName=getlocal(techCfg[tonumber(RemoveFirstChar(taskCfg.num[1]))].name)
        taskParam={techName, taskCfg.num[2]}
    elseif taskCfg.type == "jq37" then
        local buildName=getlocal(buildingCfg[taskCfg.num[1]].buildName)
        taskParam={buildName, taskCfg.num[2]}
    elseif taskCfg.type == "jq38" then
        taskParam={taskCfg.num[1]}
    end
    local taskStr = getlocal("chapterTask_"..taskCfg.type,taskParam)
    return taskStr, curNum, taskNum
end

function chapterTaskVoApi:clear()
    self.chapterIndex=nil
    self.taskProgress=nil
    self.synopsised = nil
    self.isInGuide = nil
    self.curTask = nil
    self.curStep = nil
    self.guideTCT = true
    self.taskFinishedFlag=nil
end
