
-- 船坞改造厂 单个组合技能详情小界面
dockRefitGroupSkillDetailSD=newSmallDialog:new()

function dockRefitGroupSkillDetailSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function dockRefitGroupSkillDetailSD:initOtherParams(params)
    if params.wKey then
        self.wKey = params.wKey
    end
end

function dockRefitGroupSkillDetailSD:initContent()
    
    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end
    
    local wData = dockRefitVoApi:getWeaponList(self.wKey)
    if wData == nil then
        do return end
    end
    local gSkillKey = dockRefitVoApi:getWeaponActiveGroupSkillKey(self.wKey,wData)
    if gSkillKey == nil then
        do return end
    end
    local gSkillIconSp = dockRefitVoApi:getGroupSkillIcon(wData)
    gSkillIconSp:setAnchorPoint(ccp(0,0.5))
    gSkillIconSp:setPosition(40, self.conH/2+20)
    self.contentBg:addChild(gSkillIconSp)

    local gSkillDescLb = G_addWrapLb(self.contentBg, ccp(G_getPx(gSkillIconSp)+G_getW(gSkillIconSp)+20,G_getPy(gSkillIconSp)), dockRefitVoApi:getGroupSkillDesc(self.wKey,gSkillKey), G_getLS(20,16), self.conW-(G_getPx(gSkillIconSp)+G_getW(gSkillIconSp)+15), {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

end



