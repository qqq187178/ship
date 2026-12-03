xxlSoliderVo={}

function xxlSoliderVo:new(parent, id, npcId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.str="solider"
    nc.parent=parent
    nc.id=id
    nc.npcId=npcId
    nc.cellW=XS_cellW
    nc.sx=10+(id-1)*(nc.cellW+5)
    nc.sy=15
    nc.posTb=ccp(nc.sx, nc.sy)

    nc.tSx=nc.sx
    nc.tSy=nc.sy
    nc.tPosTb=ccp(nc.tSx, nc.tSy)
    nc.centerP=ccp(nc.sx+XS_cellW*0.5, nc.sy+XS_cellW*0.5)

    nc.tRect=XXL_getRect(nc.sx, nc.sy, nc.cellW, XS_cellH)
    nc.tCenterP=nc.centerP

    nc.cfg=sxrpgCfg.heroList[npcId]
    nc.percent=nc.cfg.percent
    nc.colorType=nc.cfg.type
    nc.skill=nc.cfg.skill
    nc.effect=nc.cfg.effect
    nc.turn=nc.cfg.turn
    nc.para=nc.cfg.para
    nc.targetNum=nc.cfg.targetNum
    nc.tid=tonumber(RemoveFirstChar(nc.cfg.shipId))
    nc.fid = GetTankOrderByTankId(nc.tid)
    nc.pic = "t"..nc.fid.."_1.png"
    nc.bkgPic="xxl_p_itemBkg"..nc.colorType..".png"

    nc.attNum=nc.cfg.atk
    nc.defNum=nc.cfg.def
    nc.maxLp=nc.cfg.rage
    nc.lp=0
    nc.hp=nc.cfg.life
    nc.maxHp=nc.hp
    nc.percentNum=math.floor(nc.attNum*nc.cfg.percent)

    return nc
end