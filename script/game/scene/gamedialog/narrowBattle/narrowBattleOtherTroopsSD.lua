-- 狭路相逢他人部队信息小界面
narrowBattleOtherTroopsSD=newSmallDialog:new()

function narrowBattleOtherTroopsSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.currentShow = 0
    nc.troopData = nil
    nc.troopType = G_troopType_narrowBattle_other

    return nc
end

function narrowBattleOtherTroopsSD:disposeOther()
    AITroopsFleetVoApi:clearAITroops()
end

function narrowBattleOtherTroopsSD:initOtherParams(params)
    if params then
        if params.displayTroop then
            self.troopData = params.displayTroop
        end
    end
end

-- 需要回收处理的数据，重新此方法就行了
function narrowBattleOtherTroopsSD:disposeOther() 
    if G_editLayer and G_editLayer[self.troopType] and G_editLayer[self.troopType].dispose then
        G_editLayer[self.troopType]:dispose()
    end
end

-- 初始化内容，继承之后重写这个方法就行
function narrowBattleOtherTroopsSD:initContent()

    local bkgSp=G_addSp_noPlist(self.contentBg, "public/newUI_troops/troops_bkg.jpg", ccp(self.conW/2,self.conH), {anchorCcp=ccp(0.5,1), childNum=0})
    bkgSp:setOpacity(180)
    bkgSp:setScaleX(self.conW/640)
    bkgSp:setScaleY(self.conH/1051)

    local function switchTab(flag)
        self.currentShow=flag+1
    end
    G_addSelectTankLayer(self.troopType,self.contentBg,self.layerNum,switchTab,nil,nil,true,self.contentBg:getContentSize().height-85,{forbidPrepare = true})
end
