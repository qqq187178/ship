sioBloodVoApi={
    flyVoList={},
}

function sioBloodVoApi:flyBlood(x, y, num, type)
    self.isUsing=true

    local bloodLayer=sioFightVoApi:getBloodLayer()

    local sidx = 0
    for numStr in string.gmatch(num, "[%z\1-\127\194-\244][\128-\191]*") do
        local sp
        if type==nil or type==1 then
            sp=sioFightPool:getBloodSpList(bloodLayer, x+sidx*30, y, tonumber(numStr))
        elseif type==2 then
            sp=G_addSp(bloodLayer, ccp(x+sidx*32, y), "zjdmx_hp_lbb"..numStr..".png", {anchorCcp = ccp(0, 0)})
        elseif type==3 then
            sp=G_addSp(bloodLayer, ccp(x+sidx*28, y), "zjdmx_hp_lbc"..numStr..".png", {anchorCcp = ccp(0, 0)})
        end
        table.insert(self.flyVoList, {sp=sp, y=y+50, num=numStr, type=type})
        sidx=sidx+1
    end
end

function sioBloodVoApi:fastTick(dt)
    local len=#self.flyVoList
    for i=len,1,-1 do
        local vo=self.flyVoList[i]
        local sp=vo.sp
        local py=sp:getPositionY()
        if py>vo.y then
            table.remove(self.flyVoList, i)
            if vo.type==1 then
                sioFightPool:setBloodSpList(vo.sp, vo.num)
            else
                vo.sp:removeFromParentAndCleanup(true)
                vo.sp = nil
                vo = nil
            end
        else
            vo.sp:setPositionY(py+dt*50*3)
        end
    end
end