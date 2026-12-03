-- 新版 通用小窗口模板
-- 需要使用新版小界面的，直接继承这个类，然后重写initContent()方法就行
-- 2021.6.25 create by liupengbo
armyGatherTroopDetailSD=newSmallDialog:new()

function armyGatherTroopDetailSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.currentShow = 0
    nc.troopData = nil

    return nc
end

function armyGatherTroopDetailSD:disposeOther()
    AITroopsFleetVoApi:clearAITroops()
end

function armyGatherTroopDetailSD:initOtherParams(params)
    if params then
        if params.displayTroop then
            self.troopData = params.displayTroop
        end
    end
end

-- 初始化内容，继承之后重写这个方法就行
function armyGatherTroopDetailSD:initContent()

    heroVoApi:setHeroListForDisplay(G_troopType_armyGather_look, self.troopData.heroList)

    local function switchTab(flag)
        self.currentShow=flag+1
    end
    G_addSelectTankLayer(G_troopType_armyGather_look,self.contentBg,self.layerNum,switchTab,nil,nil,true,self.contentBg:getContentSize().height-85,{forbidPrepare = true})

    AITroopsFleetVoApi:setAITroopsTb(self.troopData.at)
    if self.troopData and self.troopData.troops then
        G_updateSelectTankLayer(G_troopType_armyGather_look,self.contentBg,self.layerNum,1,self.troopData.troops,self.troopData.hero,self.troopData.equip,self.troopData.plane,self.troopData.equipSkill,self.troopData.aitroops,self.troopData.airship)
    end
end
