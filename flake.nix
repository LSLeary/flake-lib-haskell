{
  inputs  = {};
  outputs = { self, nixpkgs }: rec {
    hpath = { prefix ? null, compiler ? null }:
      (if prefix == null then [] else [ prefix ]) ++
      (if compiler == null
       then [ "haskellPackages" ]
       else [ "haskell" "packages" compiler ]
      );
    fromHOL = comp: hol: final: prev: with prev.lib; with attrsets;
      let setAttrByPath' = base: path: to: recursiveUpdate
            { ${head path} = base.${head path}; }
            (setAttrByPath path to);
      in  setAttrByPath' prev (hpath comp)
            ((getAttrFromPath (hpath comp) prev).override (old: {
              overrides = composeExtensions (old.overrides or (_: _: {}))
                (hol final prev);
            }));
    };
}
