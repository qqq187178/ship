-- 军装制作技术 技能信息弹板
armyUniformTechSkillSD=newSmallDialog:new()

function armyUniformTechSkillSD:new(sid, sInfo)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.sid = sid
    nc.sInfo = sInfo

	return nc
end

function armyUniformTechSkillSD:initContent()
    local topBg = G_addSp(self.bgLayer,ccp(self.dialogWidth/2,self.dialogHeight-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1), childNum=0})

    local bgY = 20
    local skillBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-50), "newUI_bkg6.png", CCRect(14, 14, 1, 1), CCSizeMake(self.dialogWidth-10, self.dialogHeight-50-bgY), {anchorCcp=ccp(0.5, 1), childNum=1, opacity=0})

    local bgScale = 1
    -- 技能图标
    local iconBg = G_addSp(topBg, ccp(35, G_getH(topBg) - 100), "aumTech_skillIconBg.png", {anchorCcp=ccp(0, 0.5), childNum=1, scale=bgScale})
    local skillIcon = G_addSp(iconBg, getCenterPoint(iconBg), self.sInfo.icon, {anchorCcp=ccp(0.5, 0.5)})
    -- 技能描述
    local descLbX = 150
    local descW = G_getW(topBg) - descLbX - 10
    local descLb = G_addWrapLb(topBg, ccp(descLbX, G_getH(topBg) - 105), self.sInfo.desc, G_getLS(20, 18), descW, {anchorCcp=ccp(0, 0.5), lbType="left"})

    -- 解锁条件
    if self.sInfo.unlock == false then
        local skillCfg = self.sInfo.cfg
        local curUnlcokNum = armyUniformTechVoApi:getUnlockTotalNum()
        G_addWrapLb(topBg, ccp(G_getW(topBg)/2, 10), getlocal("auProduct_lb_unlockDesc", {curUnlcokNum, skillCfg.pointNeed}), G_getLS(20, 18), G_getW(skillBg), {anchorCcp=ccp(0.5, 0), lbType="center", fColor=ccc3(244, 135, 57)})
    end
end