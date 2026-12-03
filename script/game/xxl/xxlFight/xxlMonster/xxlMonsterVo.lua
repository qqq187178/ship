xxlMonsterVo={}

function xxlMonsterVo:new(parent, id, npcId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.str="monster"
    nc.parent=parent
    nc.cellW=XM_cellW
    nc.id=id

    local posTb=XM_mPosTb[id]
    nc.sx=posTb.x
    nc.sy=posTb.y
    nc.posTb=posTb
    nc.centerP=ccp(nc.sx+XM_cellW*0.5, nc.sy+XM_cellW*0.5)
    
    nc.tSx=XM_sx+nc.sx
    nc.tSy=XM_sy+nc.sy
    nc.tPosTb=ccp(nc.tSx, nc.tSy)
    nc.tCenterP=ccp(nc.tSx+XM_cellW*0.5, nc.tSy+XM_cellW*0.5)


    nc.cfg=sxrpgCfg.npcList[npcId]
    nc.percent=nc.cfg.percent
    nc.addLp=nc.cfg.addLp
    nc.skill=nc.cfg.skill
    nc.turn=nc.cfg.turn
    nc.effect=nc.cfg.effect
    nc.para=nc.cfg.para
    nc.targetNum=nc.cfg.targetNum
    nc.tid=tonumber(RemoveFirstChar(nc.cfg.shipId))
    nc.fid = GetTankOrderByTankId(nc.tid)
    nc.pic = "t"..nc.fid.."_1.png"
    nc.bkgPic="xxl_quan"..nc.cfg.type.."_1.png"

    nc.attNum=nc.cfg.atk
    nc.defNum=nc.cfg.def
    nc.colorType=nc.cfg.type
    nc.lp=0
    nc.maxLp=nc.cfg.rage
    nc.hp=nc.cfg.life
    nc.maxHp=nc.hp
    nc.atkCD=nc.cfg.atkCD
    nc.percentNum=math.floor(nc.attNum*nc.cfg.percent)

    return nc
end