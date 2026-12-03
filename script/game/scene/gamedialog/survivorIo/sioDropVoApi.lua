sioDropVoApi={
    dropList={},
    dropFlyList={}, --飞向玩家的掉落物品
    playerVo=nil
}

function sioDropVoApi:addDropList(dVo)
    table.insert(self.dropList, dVo)
end

function sioDropVoApi:checkDrop()
    if self.playerVo==nil then
        self.playerVo=sioFightVoApi:getPlayerVo()
    end
    local px=self.playerVo.x
    local py=self.playerVo.y
    local dr=self.playerVo:getRangeProp()
    local mLen=#self.dropList
    for i=mLen,1,-1 do
        local dropItem=self.dropList[i]
        local ix=dropItem.x
        local iy=dropItem.y
        if G_getDistance3(px, py, ix, iy, dr)==true then
            table.insert(self.dropFlyList, table.remove(self.dropList, i))
        end
    end
end

function sioDropVoApi:fastTick(dt)
    local cfg = sioFightVoApi:getCfg()
    self:checkDrop()
    if self.playerVo==nil then
        self.playerVo=sioFightVoApi:getPlayerVo()
    end
    local px=self.playerVo.x
    local py=self.playerVo.y
    local mLen=#self.dropFlyList
    for i=mLen,1,-1 do
        local dropItem=self.dropFlyList[i]
        local ix=dropItem.x
        local iy=dropItem.y

        if dropItem.speed<1 then
            dropItem.speed=cfg.pickSpeed[1]--G_getDistance(ix,iy,px,py)*10
        end
        if dropItem.time==nil then
            dropItem.time = 0
        end
        dropItem.time = dropItem.time+dt
        dropItem.speed = dropItem.speed + cfg.pickSpeed[2]*math.floor(dropItem.time)
        local sx,sy,isArray=G_moveXY3(ix, iy, px, py, dropItem.speed*dt, 10)
        dropItem:setPosition(sx,sy)
        if isArray then
            local type=dropItem.item.type
            local key=dropItem.item.key
            local num=dropItem.item.num
            table.remove(self.dropFlyList, i)
            dropItem:dispose()

            if type=="zjdmx" then
                if key=="n1" then
                    sioFightVoApi:getChapterVo():updateExp(num)
                elseif key=="n2" then
                    local panelLayer = sioFightVoApi:getPanelLayer()
                    G_addOneEff(panelLayer, ccp(G_SW*0.5, G_SH*0.5), 16, "zjdmx_fight_eff_boom", {isblend=false, isOne=true, anchorCcp=ccp(0.5,0.5), delay=0.1, childNum=-1, scale=3})
                    E_dealyFun(panelLayer, 0.5, function()
                        local damage=self.playerVo:getInfoByFight(sioPlayerVo.RATE_DMG, num)
                        sioFightVoApi:getChapterVo():allMonsterBeAtt(damage)
                    end)
                elseif key=="n3" then
                    local mLen=#self.dropList
                    for i=mLen,1,-1 do
                        table.insert(self.dropFlyList, table.remove(self.dropList, i))
                    end
                elseif key=="n4" then
                    self.playerVo:updateHp(self.playerVo:getMaxHp()*num)
                elseif key=="n5" then
                    sioFightVoApi:showSelectSkillPanel_bossTurn(1)
                elseif key=="n6" then
                    sioFightVoApi:showSelectSkillPanel_bossTurn(3)
                end
            end
        end

    end
end

-- 销毁
function sioDropVoApi:dispose()
    for k,v in pairs(self.dropList) do
        v:dispose()
    end
    self.dropList={}

    for k,v in pairs(self.dropFlyList) do
        v:dispose()
    end
    self.dropFlyList={}
    self.playerVo=nil
end
