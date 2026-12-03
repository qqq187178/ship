xxlShipVo={}

function xxlShipVo:new(id, isMask)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.id=id
    nc.cellW=100
    nc.cfg=sxrpgCfg.heroList[id]
    nc.turn=nc.cfg.turn
    nc.unlockType=nc.cfg.unlockType
    nc.unlockPara=nc.cfg.unlockPara
    nc.skill=nc.cfg.skill
    nc.percent=nc.cfg.percent
    nc.para=nc.cfg.para
    nc.targetNum=nc.cfg.targetNum

    if nc.unlockType==nil then
        isMask=false
    end

    nc.shipId=nc.cfg.shipId
    nc.tid=tonumber(RemoveFirstChar(nc.cfg.shipId))
    nc.fid = GetTankOrderByTankId(nc.tid)
    nc.colorType=nc.cfg.type
    nc.pic = "t"..nc.fid.."_1.png"
    nc.bkgStr="xxl_p_itemBkg"..nc.cfg.type..".png"
    nc.starNum=nc.cfg.star
    nc.isSelecte=false

    nc.attNum=nc.cfg.atk
    nc.defNum=nc.cfg.def
    nc.maxHp=nc.cfg.life


    if isMask==true then
        nc.isLock=true
        local lockTb=xxlMag:ins():getTroops()
        for k,v in pairs(lockTb) do
            print("lock....", id, v)
            if id==v then
                nc.isLock=false
            end
        end
    end

    return nc
end
