storyScene={
    checkPointDialog={},
    isShowed=false,
    storyDialog=nil,
}
--convertToWorldSpace
--convertToNodeSpace
--ccpMidpoint
--selectedTab 关卡首次打开的页签
function storyScene:setShow(updateTechFlag,selectedTab)
    require "luascript/script/game/scene/gamedialog/storyDialog/storyDialog"
    local selectedIndex = 0
    if selectedTab == 2 and base.he == 1 then
        if elitePointVoApi:getElitePointSwitch()==true then
            selectedIndex = 2
        else
            selectedIndex = 1
        end
    elseif selectedTab == 1 and elitePointVoApi:getElitePointSwitch()==true then
        selectedIndex = 1
    end
    self.storyDialog=storyDialog:new()
    local tbArr={}
    local equipOpenLv=base.heroEquipOpenLv or 30
    if elitePointVoApi:getElitePointSwitch()==true or (base.he==1 and playerVoApi:getPlayerLevel()>=equipOpenLv) then
        table.insert(tbArr,getlocal("RankScene_star"))
        if elitePointVoApi:getElitePointSwitch() == true then
            table.insert(tbArr,getlocal("elite_point_title"))
        end
        if (base.he == 1 and playerVoApi:getPlayerLevel()>=equipOpenLv) then
            table.insert(tbArr,getlocal("equip_explore_title"))
        end
    end
    local dialog=self.storyDialog:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("RankScene_star"),true,3)
    print("selectedIndex: ",selectedIndex)
    self.storyDialog:tabClick(selectedIndex)
    -- 判断是否需要申请科技数据
    if updateTechFlag and updateTechFlag==1 then
        self.storyDialog:updateHeadTech()
    end
    sceneGame:addChild(dialog,3)
end

function storyScene:getStoryMap(sid)
    if self.storyDialog then
        local checkPointTab = self.storyDialog:getCheckPointTab()
        if checkPointTab then
            local storyMap = checkPointTab:createStoryMap(sid)
            if storyMap then
                -- 加入到刷新队列，逐帧刷新
                table.insert(base.allNeedRefreshDialogs,8088,storyMap)
                return storyMap,checkPointTab
            end
        end
    end
    return nil
end

function storyScene:getEliteTab()
    if self.storyDialog then
        local elitePointTab = self.storyDialog:getElitePointTab()
        if elitePointTab then
            return elitePointTab
        end
    end
    return nil
end

--直接打开需要显示的关卡地图
function storyScene:getHeroEquipExplore(sid)
    if self.storyDialog then
        local heroEquipExploreTab = self.storyDialog:getHeroEquipExploreTab()
        if heroEquipExploreTab then
            local exploreMap = heroEquipExploreTab:createExploreMap(sid)
            if exploreMap then
                -- 加入到刷新队列，逐帧刷新
                table.insert(base.allNeedRefreshDialogs,8089,exploreMap)
                return exploreMap,heroEquipExploreTab
            end
        end
    end
    return nil
end

function storyScene:setShowWhenEndBattle()

end
function storyScene:setHide(hasAnim)
    if self.storyDialog~=nil then
        self.storyDialog:setDisplay(false)--todo 将领装备时进行了优化，需要测试
    end
end
function storyScene:removeDialog()
    if self.storyDialog~=nil then
        self.storyDialog=nil
    end
end

function storyScene:close()
	if self.storyDialog~=nil then
        self.storyDialog:close()
        self.storyDialog=nil
    end
end

function storyScene:realClose()
    if self.storyDialog~=nil then
        self.storyDialog:close()
        self.storyDialog=nil
    end
end

function storyScene:dispose()
    storyScene.isShowed=false
    --self.storyDialog=nil
    self:close()
    storyScene.checkPointDialog={}
end

-- 新手引导使用的移除关卡相关ui,正常操作都是手动先关闭关卡面板，然后关闭章节面板
function storyScene:disposeForNewGuid()
    print("关闭所有关卡相关ui")
    for k,v in pairs(storyScene.checkPointDialog) do
        if v ~= nil and v.parent ~= nil then
           v:removeFromParentAndCleanup(true)
        end
        v = nil
        storyScene.checkPointDialog[k] = nil
    end
    storyScene.isShowed=false
    storyScene.checkPointDialog={} 
    if self.storyDialog~=nil then
        self.storyDialog:close()
    end
    -- storyScene:close()
    self.storyDialog=nil
    
end
