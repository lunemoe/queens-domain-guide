-- Only a successful player-owned hit can add lethal damage. The enemy's
-- Kill implementation remains responsible for death, rewards and phases.
return function(state)
    local applying=false
    local function valid(o)return o and o:IsValid()end
    local function playerOwned(source)
        for _=1,4 do
            if not valid(source)then return false end
            if source==state.pawn or source==state.controller then return true end
            if source:IsA("/Script/Engine.Actor")then
                local instigator=source:GetInstigator()
                if valid(instigator)and instigator==state.pawn then return true end
                source=source:GetOwner()
            elseif source:IsA("/Script/Engine.ActorComponent")then source=source:GetOwner()
            else return false end
        end
        return false
    end
    return function(context,hit,incoming,applier,applied)
        if not state.oneHit or applying or not valid(state.pawn)then return end
        local enemy=context:get()
        if not valid(enemy)or not enemy:IsA("/Script/QueensDomain.FS_EnemyCharacterBase")or enemy.bDead then return end
        local damage=applied:get().DamageAmount
        if type(damage)~="number"or damage<=0 or not playerOwned(applier:get())then return end
        local hp=enemy.HP
        if type(hp)~="number"or hp<=0 then return end
        applying=true
        local ok,err=pcall(function()enemy:Kill(false,false)end)
        applying=false
        if ok and enemy.bDead then state.oneHitKills=(state.oneHitKills or 0)+1
        elseif ok then state.oneHitPhaseCalls=(state.oneHitPhaseCalls or 0)+1
        else state.combatError=tostring(err)end
    end
end
