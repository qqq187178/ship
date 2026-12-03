acLldjBattleReportVo = {}

function acLldjBattleReportVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end


--rid			战报id
--type 			自己是否是攻击者 1攻击 2防守
--uid 			自己的id
--name 			自己的名字
--enemyId		对方的id
--enemyName 	对方的名字
--rankChange	排名变化
function acLldjBattleReportVo:initWithData(rid, rtype, data)
    if (not data) or (not next(data)) then
        do return end
    end
	self.rid = rid
    self.rtype = rtype
	self.uid = data.uid or 0
	self.time = data.time or 0
    self.isVictory = tonumber(data.isVictory)
    self.type = data.type
    self.enemyName = data.enemyName
    self.isRead = data.isRead or false
    self.score=data.score
end

function acLldjBattleReportVo:setReportVo(content)
    local info=content.info or {}
    self.report=content.report or {}
    self.accessory=content.aey or {}
    self.hero=content.hh or {{{},0},{{},0}}
    -- self.superEquip=content.equip
    self.dmginfo=content.dmginfo
    self.armor=content.armor
    self.alienWeapon=content.alienWeapon
    self.plane=content.plane
    self.badge=info.badge
    self.superEquip=info.se
    self.initReport=true
    self.isRead=true

    local lostShip={
        attackerLost={},
        defenderLost={},
        attackerTotal={},
        defenderTotal={}
    }

    if content.destroy then
        local lostShipTab=content.destroy
        --战斗损失
        
        if lostShipTab then
            local attackerLost=lostShipTab.attacker
            local defenderLost=lostShipTab.defenser
            if attackerLost then
                lostShip.attackerLost=FormatItem({o=attackerLost},false)
            end
            if defenderLost then
                lostShip.defenderLost=FormatItem({o=defenderLost},false)
            end
        end
    end
    if content.tank then
        local tankTotal =content.tank
            if tankTotal then
                local attackerTotal = tankTotal.a
                local defenderTotal = tankTotal.d
                if attackerTotal then
                    lostShip.attackerTotal =FormatItem({o=attackerTotal},false)
                end
                if defenderTotal then
                    lostShip.defenderTotal =FormatItem({o=defenderTotal},false)
                end
            end
    end
    self.lostShip=lostShip

    local userinfo=content.info
    if userinfo.defenserLevel==0 then
        userinfo.defenserLevel=userinfo.attackerLevel
    end
    local leftUser = {userinfo.attackerVip,userinfo.attackerFc,userinfo.attackerLevel,userinfo.AAName}
    local rightUser = {userinfo.defenserVip,userinfo.defenserFc,userinfo.defenserLevel,userinfo.DAName}

    self.userinfo = {leftUser,rightUser}
    self.attackerPic = userinfo.attackerPic
    self.defenserPic = userinfo.defenserPic
    self.name = userinfo.attackerName
end
